import axios from 'axios';

const API = axios.create({ baseURL: (process.env.REACT_APP_API_URL || 'https://medical-app-backend-production-fdef.up.railway.app/api') });

export async function loadNearbyPlaces(kind, loc, signal) {
  const res = await API.post('/places/nearby', {
    kind, lat: Number(Number(loc.lat).toFixed(3)), lng: Number(Number(loc.lng).toFixed(3)),
  }, { signal, timeout: 34000 });
  if (!Array.isArray(res.data?.places)) throw new Error('Map directory returned an unexpected response');
  return res.data.places;
}

// External map tags are untrusted. React escapes text; Leaflet HTML popups need escaping.
export function escapeMapText(value) {
  return String(value ?? '').replace(/[&<>"']/g, c => ({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
}

export function openNearbyMaps(kind, loc) {
  if (!loc) return;
  const label = kind === 'hospital' ? 'hospitals' : 'pharmacies';
  const q = encodeURIComponent(label + ' near ' + loc.lat.toFixed(3) + ',' + loc.lng.toFixed(3));
  window.open('https://www.google.com/maps/search/?api=1&query=' + q, '_blank', 'noopener,noreferrer');
}
