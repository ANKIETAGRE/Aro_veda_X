"""Nearby public map listings; no account data or precise GPS is persisted."""
import math
import os
import re
import threading
import time
from collections import OrderedDict

import requests
from flask import Blueprint, jsonify, request

live_places_bp = Blueprint("live_places", __name__, url_prefix="/api/places")
OVERPASS_URL = os.getenv("OVERPASS_URL", "https://overpass.private.coffee/api/interpreter")
CACHE_TTL = 300
CACHE_LIMIT = 100
RADIUS_METRES = {"pharmacy": 4000, "hospital": 8000}
_cache = OrderedDict()
_lock = threading.Lock()
_last_query = 0.0

class PlaceLookupUnavailable(Exception):
    pass

def clean(value, default="", max_length=250):
    return str(value).strip()[:max_length] if value is not None and str(value).strip() else default

def safe_phone(value):
    value = clean(value, max_length=50)
    value = value.split(";")[0].strip()
    return value if re.fullmatch(r"[+0-9 ()\-.]{5,32}", value) else ""

def distance_km(lat, lng, other_lat, other_lng):
    a = math.sin(math.radians(other_lat-lat)/2)**2 + math.cos(math.radians(lat))*math.cos(math.radians(other_lat))*math.sin(math.radians(other_lng-lng)/2)**2
    return 6371 * 2 * math.asin(min(1, math.sqrt(a)))

def opening_24h(value):
    return re.sub(r"\s+", "", value).lower() in {"24/7", "mo-su00:00-24:00"}

def make_place(element, kind, lat, lng):
    t = element.get("tags") or {}
    point = element.get("center") or element
    try:
        p_lat, p_lng = float(point["lat"]), float(point["lon"])
        if not (-90 <= p_lat <= 90 and -180 <= p_lng <= 180):
            return None
    except (TypeError, KeyError, ValueError):
        return None
    name = clean(t.get("name") or t.get("name:en") or t.get("brand"))
    if not name:
        return None
    area = clean(t.get("addr:suburb") or t.get("addr:neighbourhood") or t.get("addr:city"))
    address = ", ".join(dict.fromkeys(clean(t.get(key)) for key in ("addr:housenumber", "addr:street", "addr:suburb", "addr:city", "addr:postcode") if clean(t.get(key))))
    hours = clean(t.get("opening_hours"), "Hours not listed")
    result = {
        "id": f"osm-{element.get('type')}-{element.get('id')}",
        "name": name, "address": address or area or "Address not listed; use map pin",
        "area": area or "Mapped nearby", "city": clean(t.get("addr:city")),
        "phone": safe_phone(t.get("contact:phone") or t.get("phone")),
        "latitude": p_lat, "longitude": p_lng,
        "distance_km": round(distance_km(lat, lng, p_lat, p_lng), 2),
        "rating": None, "source": "OpenStreetMap", "opening_hours": hours,
    }
    if kind == "pharmacy":
        result.update({
            "is_24hrs": opening_24h(hours), "home_delivery": t.get("delivery") == "yes",
            "has_generic": False, "has_ayurvedic": False, "owner_name": "",
            "open_time": "", "close_time": "",
        })
    else:
        is_clinic = t.get("amenity") == "clinic" or t.get("healthcare") == "clinic"
        result.update({
            "hospital_type": "Clinic" if is_clinic else "Hospital",
            "specializations": clean(t.get("healthcare:speciality")),
            "has_emergency": t.get("emergency") == "yes",
            "has_icu": False, "has_ambulance": False, "emergency_phone": "",
            "total_beds": None, "timings": hours,
        })
    return result

def query_places(kind, lat, lng):
    global _last_query
    # Round to ~110 metres, keep only a short-lived anonymous lookup cache.
    lat, lng = round(lat, 3), round(lng, 3)
    key = (kind, lat, lng)
    if not _lock.acquire(timeout=4):
        raise PlaceLookupUnavailable("Lookup busy; try again shortly")
    try:
        now = time.monotonic()
        cached = _cache.get(key)
        if cached and now - cached[0] < CACHE_TTL:
            _cache.move_to_end(key)
            return cached[1]
        # Bound request concurrency and do not repeatedly call the volunteer service.
        if now - _last_query < 1:
            raise PlaceLookupUnavailable("Lookup busy; try again shortly")
        _last_query = now
        radius = RADIUS_METRES[kind]
        around = f"(around:{radius},{lat:.3f},{lng:.3f})"
        filters = ['["amenity"="pharmacy"]', '["shop"="chemist"]'] if kind == "pharmacy" else ['["amenity"~"^(hospital|clinic)$"]', '["healthcare"~"^(hospital|clinic)$"]']
        query = "[out:json][timeout:18];(" + "".join("nwr" + f + around + ";" for f in filters) + ");out center 300;"
        try:
            response = requests.post(OVERPASS_URL, data={"data": query}, headers={"User-Agent": "AroVeda-X-Portfolio/1.0 (+https://github.com/ANKIETAGRE/Aro_veda_X)", "Accept": "application/json"}, timeout=(5, 23))
            response.raise_for_status()
            payload = response.json()
            if not isinstance(payload, dict) or payload.get("remark") or not isinstance(payload.get("elements"), list):
                raise ValueError("Incomplete map response")
        except (requests.RequestException, ValueError, TypeError):
            raise PlaceLookupUnavailable("Map directory temporarily unavailable") from None
        places = []
        seen = set()
        for element in payload["elements"]:
            if not isinstance(element, dict):
                continue
            place = make_place(element, kind, lat, lng)
            if not place or place["distance_km"] > radius / 1000 + 0.2:
                continue
            dedupe = (place["name"].casefold(), round(place["latitude"], 4), round(place["longitude"], 4))
            if dedupe not in seen:
                seen.add(dedupe)
                places.append(place)
        places.sort(key=lambda p: (p["distance_km"], p["name"]))
        result = places[:80]
        _cache[key] = (time.monotonic(), result)
        _cache.move_to_end(key)
        while len(_cache) > CACHE_LIMIT:
            _cache.popitem(last=False)
        return result
    finally:
        _lock.release()

@live_places_bp.route("/nearby", methods=["POST"])
def nearby():
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return jsonify({"error": "A location is required."}), 400
    kind = data.get("kind")
    if not isinstance(kind, str) or kind not in RADIUS_METRES:
        return jsonify({"error": "Choose pharmacy or hospital."}), 400
    try:
        lat, lng = float(data.get("lat")), float(data.get("lng"))
        if not (-90 <= lat <= 90 and -180 <= lng <= 180):
            raise ValueError()
    except (TypeError, ValueError):
        return jsonify({"error": "Invalid map location."}), 400
    try:
        places = query_places(kind, lat, lng)
        return jsonify({"places": places, "radius_km": RADIUS_METRES[kind]/1000, "source": "OpenStreetMap", "notice": "Mapped listings only; confirm hours, services and stock directly."})
    except PlaceLookupUnavailable as err:
        return jsonify({"error": str(err), "source": "OpenStreetMap"}), 503
