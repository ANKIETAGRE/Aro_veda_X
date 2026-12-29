-- AroVeda-X portfolio demo only. Run once on a NEW, empty PostgreSQL database.
-- DDL generated from existing ORM models; original reference data and fictional accounts.
BEGIN;
CREATE TABLE chemist_shops (
	id SERIAL NOT NULL, 
	name VARCHAR(200) NOT NULL, 
	address TEXT, 
	area VARCHAR(100), 
	city VARCHAR(100), 
	phone VARCHAR(20), 
	owner_name VARCHAR(100), 
	open_time VARCHAR(20), 
	close_time VARCHAR(20), 
	is_24hrs BOOLEAN, 
	has_generic BOOLEAN, 
	has_ayurvedic BOOLEAN, 
	home_delivery BOOLEAN, 
	latitude NUMERIC(10, 8), 
	longitude NUMERIC(11, 8), 
	rating NUMERIC(2, 1), 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id)
);

CREATE TABLE hospitals (
	id SERIAL NOT NULL, 
	name VARCHAR(200) NOT NULL, 
	address TEXT, 
	area VARCHAR(100), 
	city VARCHAR(100), 
	state VARCHAR(100), 
	phone VARCHAR(20), 
	emergency_phone VARCHAR(20), 
	email VARCHAR(150), 
	hospital_type VARCHAR(50), 
	specializations TEXT, 
	total_beds INTEGER, 
	has_emergency BOOLEAN, 
	has_icu BOOLEAN, 
	has_ambulance BOOLEAN, 
	latitude NUMERIC(10, 8), 
	longitude NUMERIC(11, 8), 
	timings VARCHAR(100), 
	website VARCHAR(200), 
	rating NUMERIC(2, 1), 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id)
);

CREATE TABLE medicines (
	id SERIAL NOT NULL, 
	name VARCHAR(200) NOT NULL, 
	type VARCHAR(100), 
	description TEXT, 
	PRIMARY KEY (id)
);

CREATE TABLE notifications (
	id SERIAL NOT NULL, 
	recipient_type VARCHAR(10), 
	recipient_id INTEGER NOT NULL, 
	message TEXT NOT NULL, 
	is_read BOOLEAN, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id)
);

CREATE TABLE patients (
	id SERIAL NOT NULL, 
	full_name VARCHAR(150) NOT NULL, 
	email VARCHAR(150) NOT NULL, 
	phone VARCHAR(20), 
	age INTEGER, 
	gender VARCHAR(10), 
	blood_group VARCHAR(5), 
	address TEXT, 
	password_hash VARCHAR(255), 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	UNIQUE (email)
);

CREATE TABLE specializations (
	id SERIAL NOT NULL, 
	name VARCHAR(100) NOT NULL, 
	description TEXT, 
	PRIMARY KEY (id), 
	UNIQUE (name)
);

CREATE TABLE symptoms (
	id SERIAL NOT NULL, 
	name VARCHAR(150) NOT NULL, 
	description TEXT, 
	PRIMARY KEY (id), 
	UNIQUE (name)
);

CREATE TABLE diseases (
	id SERIAL NOT NULL, 
	name VARCHAR(200) NOT NULL, 
	description TEXT, 
	specialization_id INTEGER, 
	severity VARCHAR(20), 
	PRIMARY KEY (id), 
	UNIQUE (name), 
	FOREIGN KEY(specialization_id) REFERENCES specializations (id)
);

CREATE TABLE doctors (
	id SERIAL NOT NULL, 
	full_name VARCHAR(150) NOT NULL, 
	email VARCHAR(150) NOT NULL, 
	phone VARCHAR(20), 
	specialization_id INTEGER, 
	qualification VARCHAR(200), 
	experience_years INTEGER, 
	hospital_name VARCHAR(200), 
	hospital_address TEXT, 
	latitude NUMERIC(10, 8), 
	longitude NUMERIC(11, 8), 
	available_days VARCHAR(100), 
	available_from TIME WITHOUT TIME ZONE, 
	available_to TIME WITHOUT TIME ZONE, 
	consultation_fee NUMERIC(10, 2), 
	bio TEXT, 
	is_active BOOLEAN, 
	password_hash VARCHAR(255), 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	UNIQUE (email), 
	FOREIGN KEY(specialization_id) REFERENCES specializations (id)
);

CREATE TABLE medical_documents (
	id SERIAL NOT NULL, 
	patient_id INTEGER NOT NULL, 
	title VARCHAR(255) NOT NULL, 
	doc_type VARCHAR(100) NOT NULL, 
	category VARCHAR(100), 
	description TEXT, 
	file_data TEXT NOT NULL, 
	file_name VARCHAR(255) NOT NULL, 
	file_type VARCHAR(50) NOT NULL, 
	file_size INTEGER, 
	doctor_name VARCHAR(150), 
	hospital_name VARCHAR(200), 
	report_date DATE, 
	tags VARCHAR(500), 
	is_important BOOLEAN, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	updated_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(patient_id) REFERENCES patients (id)
);

CREATE TABLE symptom_logs (
	id SERIAL NOT NULL, 
	patient_id INTEGER, 
	symptoms_entered TEXT, 
	predicted_disease VARCHAR(200), 
	confidence_score NUMERIC(5, 2), 
	checked_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(patient_id) REFERENCES patients (id)
);

CREATE TABLE appointments (
	id SERIAL NOT NULL, 
	patient_id INTEGER NOT NULL, 
	doctor_id INTEGER NOT NULL, 
	appointment_date DATE NOT NULL, 
	appointment_time TIME WITHOUT TIME ZONE NOT NULL, 
	status VARCHAR(20), 
	reason TEXT, 
	notes TEXT, 
	treatment_details TEXT, 
	patient_note TEXT, 
	doc_file_data TEXT, 
	doc_file_name VARCHAR(255), 
	doc_file_type VARCHAR(50), 
	doc_title VARCHAR(255), 
	prescription_text TEXT, 
	prescription_date TIMESTAMP WITHOUT TIME ZONE, 
	follow_up_date DATE, 
	diagnosis TEXT, 
	created_at TIMESTAMP WITHOUT TIME ZONE, 
	updated_at TIMESTAMP WITHOUT TIME ZONE, 
	PRIMARY KEY (id), 
	FOREIGN KEY(patient_id) REFERENCES patients (id), 
	FOREIGN KEY(doctor_id) REFERENCES doctors (id)
);

CREATE TABLE disease_medicines (
	disease_id INTEGER NOT NULL, 
	medicine_id INTEGER NOT NULL, 
	dosage_instructions TEXT, 
	PRIMARY KEY (disease_id, medicine_id), 
	FOREIGN KEY(disease_id) REFERENCES diseases (id), 
	FOREIGN KEY(medicine_id) REFERENCES medicines (id)
);

CREATE TABLE disease_symptoms (
	disease_id INTEGER NOT NULL, 
	symptom_id INTEGER NOT NULL, 
	weight NUMERIC(3, 2), 
	PRIMARY KEY (disease_id, symptom_id), 
	FOREIGN KEY(disease_id) REFERENCES diseases (id), 
	FOREIGN KEY(symptom_id) REFERENCES symptoms (id)
);

CREATE TABLE precautions (
	id SERIAL NOT NULL, 
	disease_id INTEGER, 
	precaution TEXT NOT NULL, 
	PRIMARY KEY (id), 
	FOREIGN KEY(disease_id) REFERENCES diseases (id)
);

INSERT INTO specializations (name, description) VALUES
('General Physician', 'General medicine and primary care'),
('Cardiologist', 'Heart and cardiovascular diseases'),
('Dermatologist', 'Skin, hair and nail conditions'),
('Neurologist', 'Brain and nervous system disorders'),
('Orthopedist', 'Bone and joint disorders'),
('Pulmonologist', 'Lung and respiratory diseases'),
('Gastroenterologist', 'Digestive system disorders'),
('ENT Specialist', 'Ear, nose and throat conditions'),
('Psychiatrist', 'Mental health disorders'),
('Diabetologist', 'Diabetes and endocrine disorders');

INSERT INTO symptoms (name) VALUES
('fever'), ('headache'), ('cough'), ('cold'), ('sore throat'),
('fatigue'), ('body ache'), ('nausea'), ('vomiting'), ('diarrhea'),
('chest pain'), ('shortness of breath'), ('skin rash'), ('itching'),
('joint pain'), ('back pain'), ('dizziness'), ('loss of appetite'),
('abdominal pain'), ('runny nose'), ('sneezing'), ('chills'),
('sweating'), ('weight loss'), ('frequent urination'), ('blurred vision'),
('palpitations'), ('swollen lymph nodes'), ('muscle weakness'), ('anxiety');

INSERT INTO diseases (name, description, specialization_id, severity) VALUES
('Common Cold', 'Viral infection of upper respiratory tract', 1, 'Mild'),
('Influenza', 'Contagious respiratory illness caused by flu viruses', 1, 'Moderate'),
('COVID-19', 'Infectious disease caused by SARS-CoV-2 virus', 6, 'Severe'),
('Migraine', 'Recurring headaches with moderate to severe pain', 4, 'Moderate'),
('Hypertension', 'High blood pressure condition', 2, 'Moderate'),
('Diabetes Type 2', 'Chronic condition affecting blood sugar levels', 10, 'Moderate'),
('Pneumonia', 'Infection inflaming air sacs in lungs', 6, 'Severe'),
('Gastroenteritis', 'Inflammation of stomach and intestines', 7, 'Mild'),
('Dengue Fever', 'Mosquito-borne viral disease', 1, 'Severe'),
('Eczema', 'Inflammatory skin condition causing itchy rash', 3, 'Mild'),
('Arthritis', 'Inflammation of one or more joints', 5, 'Moderate'),
('Anxiety Disorder', 'Mental health condition causing excessive worry', 9, 'Moderate'),
('Sinusitis', 'Inflammation of sinuses causing congestion', 8, 'Mild'),
('Typhoid', 'Bacterial infection spread through contaminated food/water', 1, 'Severe'),
('Asthma', 'Chronic condition affecting airways in lungs', 6, 'Moderate');

INSERT INTO disease_symptoms VALUES (1,3,1.0),(1,4,1.0),(1,20,0.8),(1,21,0.8),(1,5,0.7),(1,6,0.6);

INSERT INTO disease_symptoms VALUES (2,1,1.0),(2,3,0.9),(2,7,1.0),(2,6,0.9),(2,2,0.8),(2,22,0.8);

INSERT INTO disease_symptoms VALUES (3,1,1.0),(3,3,1.0),(3,6,1.0),(3,12,0.9),(3,7,0.8),(3,18,0.7);

INSERT INTO disease_symptoms VALUES (4,2,1.0),(4,17,0.8),(4,8,0.7),(4,6,0.6);

INSERT INTO disease_symptoms VALUES (5,2,0.9),(5,11,0.8),(5,17,0.7),(5,27,0.9);

INSERT INTO disease_symptoms VALUES (6,25,1.0),(6,26,0.9),(6,24,0.8),(6,6,0.7),(6,18,0.7);

INSERT INTO disease_symptoms VALUES (7,1,1.0),(7,3,1.0),(7,12,1.0),(7,11,0.9),(7,6,0.8),(7,22,0.7);

INSERT INTO disease_symptoms VALUES (8,9,1.0),(8,10,1.0),(8,8,0.9),(8,19,0.9),(8,1,0.6),(8,18,0.7);

INSERT INTO disease_symptoms VALUES (9,1,1.0),(9,2,0.9),(9,7,1.0),(9,13,0.8),(9,22,0.9),(9,28,0.8);

INSERT INTO disease_symptoms VALUES (10,13,1.0),(10,14,1.0),(10,3,0.3);

INSERT INTO disease_symptoms VALUES (11,15,1.0),(11,16,0.9),(11,29,0.8),(11,7,0.7);

INSERT INTO disease_symptoms VALUES (12,30,1.0),(12,27,0.9),(12,6,0.7),(12,2,0.6);

INSERT INTO disease_symptoms VALUES (13,2,0.9),(13,20,1.0),(13,5,0.8),(13,21,0.7),(13,4,0.8);

INSERT INTO disease_symptoms VALUES (14,1,1.0),(14,18,0.9),(14,19,0.8),(14,2,0.8),(14,6,1.0),(14,23,0.8);

INSERT INTO disease_symptoms VALUES (15,12,1.0),(15,3,0.9),(15,11,0.9),(15,6,0.7);

INSERT INTO medicines (name, type, description) VALUES
('Paracetamol', 'Painkiller/Antipyretic', 'Reduces fever and relieves mild pain'),
('Ibuprofen', 'NSAID', 'Anti-inflammatory and pain relief'),
('Cetirizine', 'Antihistamine', 'Relieves allergy symptoms'),
('Amoxicillin', 'Antibiotic', 'Treats bacterial infections'),
('Metformin', 'Antidiabetic', 'Controls blood sugar levels'),
('Atorvastatin', 'Statin', 'Lowers cholesterol'),
('Salbutamol Inhaler', 'Bronchodilator', 'Relieves asthma symptoms'),
('ORS Solution', 'Rehydration', 'Oral rehydration salts for dehydration'),
('Azithromycin', 'Antibiotic', 'Treats respiratory and other infections'),
('Loratadine', 'Antihistamine', 'Long-acting allergy relief'),
('Omeprazole', 'Proton Pump Inhibitor', 'Reduces stomach acid'),
('Sertraline', 'Antidepressant/Anxiolytic', 'Treats anxiety and depression'),
('Sumatriptan', 'Triptan', 'Treats migraines'),
('Amlodipine', 'Calcium Channel Blocker', 'Treats high blood pressure'),
('Doxycycline', 'Antibiotic', 'Treats dengue and other infections');

INSERT INTO disease_medicines VALUES (1,1,'500mg every 6 hours'),(1,3,'10mg once daily');

INSERT INTO disease_medicines VALUES (2,1,'500mg every 6 hours'),(2,2,'400mg every 8 hours');

INSERT INTO disease_medicines VALUES (3,1,'500mg every 6 hours'),(3,9,'500mg once daily for 5 days');

INSERT INTO disease_medicines VALUES (4,13,'50mg at onset of headache'),(4,2,'400mg as needed');

INSERT INTO disease_medicines VALUES (5,14,'5mg once daily'),(5,6,'10mg once daily');

INSERT INTO disease_medicines VALUES (6,5,'500mg twice daily with meals');

INSERT INTO disease_medicines VALUES (7,9,'500mg once daily'),(7,4,'500mg thrice daily');

INSERT INTO disease_medicines VALUES (8,8,'As directed on packet'),(8,11,'20mg once daily');

INSERT INTO disease_medicines VALUES (9,1,'500mg every 6 hours'),(9,15,'100mg twice daily');

INSERT INTO disease_medicines VALUES (10,10,'10mg once daily'),(10,3,'10mg once daily');

INSERT INTO disease_medicines VALUES (11,2,'400mg twice daily'),(11,1,'500mg as needed');

INSERT INTO disease_medicines VALUES (12,12,'50mg once daily');

INSERT INTO disease_medicines VALUES (13,3,'10mg once daily'),(13,1,'500mg as needed');

INSERT INTO disease_medicines VALUES (14,4,'500mg thrice daily'),(14,1,'500mg every 6 hours');

INSERT INTO disease_medicines VALUES (15,7,'2 puffs when needed');

INSERT INTO precautions (disease_id, precaution) VALUES
(1,'Rest and stay hydrated'),(1,'Avoid cold drinks and exposure to cold air'),(1,'Wash hands frequently'),
(2,'Isolate yourself to avoid spreading'),(2,'Stay hydrated and rest'),(2,'Seek medical help if symptoms worsen'),
(3,'Wear a mask in public places'),(3,'Maintain social distancing'),(3,'Get vaccinated'),
(4,'Rest in a dark and quiet room'),(4,'Avoid screens and bright lights'),(4,'Stay hydrated'),
(5,'Monitor blood pressure regularly'),(5,'Reduce salt intake'),(5,'Exercise regularly and avoid stress'),
(6,'Monitor blood sugar regularly'),(6,'Follow a low-sugar diet'),(6,'Exercise daily'),
(7,'Complete the full course of antibiotics'),(7,'Rest and stay warm'),(7,'Seek immediate medical care'),
(8,'Stay hydrated with ORS'),(8,'Avoid solid foods until vomiting stops'),(8,'Wash hands before eating'),
(9,'Use mosquito repellent'),(9,'Wear full-sleeve clothing'),(9,'Avoid stagnant water near home'),
(10,'Avoid scratching affected areas'),(10,'Use moisturizer regularly'),(10,'Identify and avoid triggers'),
(11,'Do gentle exercises to keep joints mobile'),(11,'Apply hot/cold packs'),(11,'Maintain healthy weight'),
(12,'Practice deep breathing and meditation'),(12,'Seek therapy or counseling'),(12,'Maintain a regular sleep schedule'),
(13,'Inhale steam regularly'),(13,'Use saline nasal spray'),(13,'Stay hydrated'),
(14,'Drink only boiled or purified water'),(14,'Eat freshly cooked food'),(14,'Wash hands before meals'),
(15,'Identify and avoid asthma triggers'),(15,'Always carry your inhaler'),(15,'Avoid smoke and pollution');

INSERT INTO patients (full_name,email,gender,age,password_hash,created_at) VALUES ('Demo Patient','patient@example.invalid','Other',30,'scrypt:32768:8:1$T9Fc1lExrS5zflwp$5132128bbf2a53913198493cd02b4d7a9702dfba72cf31623b26029be808e5a12df642d52f02e0eb718d9c030f4c52f91786ae2fb5de02202f214750935cb9c4',now());

INSERT INTO doctors (full_name,email,specialization_id,qualification,experience_years,hospital_name,hospital_address,latitude,longitude,available_days,available_from,available_to,consultation_fee,bio,is_active,password_hash,created_at) VALUES ('Demo General Physician','doctor@example.invalid',1,'DEMO',10,'Demo Medical Centre','Fictional demonstration address',26.9124,75.7873,'Mon,Tue,Wed,Thu,Fri','09:00','17:00',500,'Fictional profile for portfolio demonstration',true,'scrypt:32768:8:1$T9Fc1lExrS5zflwp$5132128bbf2a53913198493cd02b4d7a9702dfba72cf31623b26029be808e5a12df642d52f02e0eb718d9c030f4c52f91786ae2fb5de02202f214750935cb9c4',now()), ('Demo Cardiologist','cardiology@example.invalid',2,'DEMO',8,'Demo Medical Centre','Fictional demonstration address',26.9150,75.7890,'Mon,Wed,Fri','09:00','17:00',600,'Fictional profile for portfolio demonstration',true,null,now()), ('Demo Dermatologist','dermatology@example.invalid',3,'DEMO',7,'Demo Medical Centre','Fictional demonstration address',26.9180,75.7900,'Tue,Thu,Sat','09:00','17:00',600,'Fictional profile for portfolio demonstration',true,null,now());
COMMIT;
