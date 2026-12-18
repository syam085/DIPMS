-- ===========================================
-- DIPMS - SAMPLE DATA
-- Schema: dipms
-- All patients and physicians are FICTIONAL.
-- Drug-drug interactions are well-documented ones, simplified
-- for teaching. This is not clinical guidance.
-- Run after dipms_schema.sql.
-- ===========================================

USE `dipms`;
SET FOREIGN_KEY_CHECKS = 1;

-- --------------------------
-- Patient (fictional)
-- --------------------------
INSERT INTO Patient (PatientID, Patient_Name, DOB, Address, Phone, EmergencyContact) VALUES
(1,  'Alex Morgan',     '1958-03-14', '12 Elm St, Boston, MA',       '555-0101', 'Jamie Morgan'),
(2,  'Priya Raman',     '1949-07-22', '48 Oak Ave, Cambridge, MA',   '555-0102', 'Arun Raman'),
(3,  'Daniel Okafor',   '1971-11-05', '9 Pine Rd, Somerville, MA',   '555-0103', 'Grace Okafor'),
(4,  'Maria Lopez',     '1963-01-30', '77 Maple Dr, Quincy, MA',     '555-0104', 'Luis Lopez'),
(5,  'Chen Wei',        '1944-09-18', '3 Birch Ln, Newton, MA',      '555-0105', 'Lin Wei'),
(6,  'Fatima Hassan',   '1967-05-09', '150 Cedar St, Medford, MA',   '555-0106', 'Omar Hassan'),
(7,  'Samuel Brooks',   '1990-12-01', '22 Spruce Ct, Malden, MA',    '555-0107', 'Ella Brooks'),
(8,  'Anika Patel',     '1985-04-27', '61 Willow Way, Waltham, MA',  '555-0108', 'Ravi Patel'),
(9,  'Thomas Nguyen',   '1952-08-15', '5 Ash Pl, Brookline, MA',     '555-0109', 'Mai Nguyen'),
(10, 'Grace Kim',       '1998-02-11', '88 Poplar St, Everett, MA',   '555-0110', 'Joon Kim'),
(11, 'Robert Walsh',    '1960-06-03', '19 Hawthorn Rd, Dedham, MA',  '555-0111', 'Ann Walsh'),
(12, 'Leila Haddad',    '1979-10-20', '240 Linden Ave, Revere, MA',  '555-0112', 'Sami Haddad');

-- --------------------------
-- Physician (fictional)
-- --------------------------
INSERT INTO Physician (PhysicianID, PhysicianName, Speciality) VALUES
(1, 'Dr. Helen Carter',  'Internal Medicine'),
(2, 'Dr. Marcus Reed',   'Cardiology'),
(3, 'Dr. Sofia Alvarez', 'Family Medicine'),
(4, 'Dr. James Liu',     'Pulmonology'),
(5, 'Dr. Nora Bennett',  'Endocrinology'),
(6, 'Dr. Owen Price',    'Infectious Disease');

-- --------------------------
-- Drug
-- --------------------------
INSERT INTO Drug (DrugID, DrugName, Category, DosageForm, Common_Sideeffects) VALUES
(101, 'Amoxicillin',    'Antibiotic',              'Capsule', 'Diarrhoea, nausea, rash'),
(102, 'Ibuprofen',      'NSAID',                   'Tablet',  'Stomach upset, heartburn'),
(103, 'Metformin',      'Antidiabetic',            'Tablet',  'Nausea, diarrhoea, bloating'),
(104, 'Lisinopril',     'ACE Inhibitor',           'Tablet',  'Dry cough, dizziness'),
(105, 'Atorvastatin',   'Statin',                  'Tablet',  'Muscle aches, headache'),
(106, 'Loratadine',     'Antihistamine',           'Tablet',  'Headache, dry mouth'),
(107, 'Omeprazole',     'Proton Pump Inhibitor',   'Capsule', 'Headache, abdominal pain'),
(108, 'Azithromycin',   'Antibiotic',              'Tablet',  'Diarrhoea, stomach cramps'),
(109, 'Acetaminophen',  'Analgesic',               'Tablet',  'Liver injury at high doses'),
(110, 'Albuterol',      'Bronchodilator',          'Inhaler', 'Tremor, fast heart rate'),
(111, 'Warfarin',       'Anticoagulant',           'Tablet',  'Bleeding, bruising'),
(112, 'Simvastatin',    'Statin',                  'Tablet',  'Muscle aches, constipation'),
(113, 'Clarithromycin', 'Antibiotic',              'Tablet',  'Taste change, nausea'),
(114, 'Clopidogrel',    'Antiplatelet',            'Tablet',  'Bleeding, bruising'),
(115, 'Spironolactone', 'Potassium-sparing Diuretic', 'Tablet', 'High potassium, dizziness'),
(116, 'Propranolol',    'Beta Blocker (non-selective)', 'Tablet', 'Fatigue, cold hands');

-- --------------------------
-- Drug_Interaction (well-documented pairs, simplified)
-- Each pair stored once; queries check both orders.
-- --------------------------
INSERT INTO Drug_Interaction (DrugInteractionID, Drug1_ID, Drug2_ID, Severity, Description) VALUES
(1, 111, 102, 'Severe',   'NSAID adds to anticoagulant effect: higher bleeding risk'),
(2, 112, 113, 'Severe',   'CYP3A4 inhibition raises simvastatin level: myopathy risk'),
(3, 104, 102, 'Moderate', 'NSAID blunts ACE inhibitor effect; kidney injury risk'),
(4, 114, 107, 'Moderate', 'CYP2C19 inhibition reduces clopidogrel activation'),
(5, 104, 115, 'Moderate', 'Both raise serum potassium: hyperkalaemia risk'),
(6, 116, 110, 'Severe',   'Non-selective beta blocker opposes bronchodilator'),
(7, 105, 113, 'Moderate', 'CYP3A4 inhibition raises atorvastatin level'),
(8, 111, 109, 'Mild',     'Regular high-dose use can raise INR');

-- --------------------------
-- Prescription
-- Interacting combinations are included on purpose so the
-- safety queries have something to find.
-- --------------------------
INSERT INTO Prescription (PrescriptionID, PatientID, PhysicianID, DrugID, StartDate, EndDate) VALUES
-- Patient 1: lisinopril + ibuprofen, same physician
(1001, 1, 1, 104, '2026-01-05', '2026-12-31'),
(1002, 1, 1, 102, '2026-03-10', '2026-03-24'),
-- Patient 2: warfarin + ibuprofen, same physician (severe)
(1003, 2, 2, 111, '2025-11-12', '2026-11-12'),
(1004, 2, 2, 102, '2026-02-02', '2026-02-16'),
(1005, 2, 2, 109, '2026-04-20', '2026-05-04'),
-- Patient 3: simvastatin (Dr Carter) + clarithromycin (Dr Price): different physicians
(1006, 3, 1, 112, '2025-12-01', '2026-12-01'),
(1007, 3, 6, 113, '2026-06-15', '2026-06-29'),
-- Patient 4: clopidogrel + omeprazole, same physician
(1008, 4, 2, 114, '2026-01-20', '2026-07-20'),
(1009, 4, 2, 107, '2026-01-20', '2026-07-20'),
-- Patient 5: lisinopril + spironolactone, same physician; metformin
(1010, 5, 2, 104, '2025-10-01', '2026-10-01'),
(1011, 5, 2, 115, '2026-05-11', '2026-11-11'),
(1012, 5, 5, 103, '2025-10-01', '2026-10-01'),
-- Patient 6: lisinopril + ibuprofen again (second patient with this pair)
(1013, 6, 3, 104, '2026-02-14', '2026-12-31'),
(1014, 6, 3, 102, '2026-08-01', '2026-08-10'),
-- Patient 7: asthma, albuterol + propranolol from different physicians
(1015, 7, 4, 110, '2026-03-03', '2026-12-31'),
(1016, 7, 2, 116, '2026-09-09', '2026-12-09'),
-- Patient 8: no interactions
(1017, 8, 3, 101, '2026-04-02', '2026-04-09'),
(1018, 8, 3, 106, '2026-05-15', '2026-06-15'),
-- Patient 9: atorvastatin + clarithromycin, same physician
(1019, 9, 6, 105, '2025-09-01', '2026-09-01'),
(1020, 9, 6, 113, '2026-01-12', '2026-01-26'),
-- Patient 10: no interactions
(1021, 10, 4, 108, '2026-07-07', '2026-07-12'),
(1022, 10, 4, 110, '2026-07-07', '2026-12-31'),
-- Patient 11: metformin + atorvastatin, no interaction
(1023, 11, 5, 103, '2025-08-18', '2026-08-18'),
(1024, 11, 5, 105, '2025-08-18', '2026-08-18'),
-- Patient 12: warfarin + acetaminophen from different physicians
(1025, 12, 1, 111, '2026-02-01', '2027-02-01'),
(1026, 12, 3, 109, '2026-10-05', '2026-10-19');

-- --------------------------
-- Adverse_Effects
-- Severity uses one scale: Mild / Moderate / Severe
-- --------------------------
INSERT INTO Adverse_Effects (EventID, PatientID, DrugID, EventDate, Severity, Description) VALUES
(1,  2,  111, '2026-02-10', 'Severe',   'Gastrointestinal bleed, admitted'),
(2,  2,  102, '2026-02-10', 'Moderate', 'Epigastric pain with black stools'),
(3,  1,  104, '2026-01-20', 'Mild',     'Dry cough'),
(4,  1,  102, '2026-03-20', 'Moderate', 'Raised serum creatinine'),
(5,  3,  112, '2026-06-25', 'Severe',   'Muscle pain with high CK'),
(6,  5,  115, '2026-06-30', 'Moderate', 'Potassium 5.9 mmol/L'),
(7,  5,  104, '2026-06-30', 'Moderate', 'Dizziness on standing'),
(8,  7,  116, '2026-09-20', 'Severe',   'Wheeze, asthma exacerbation'),
(9,  8,  101, '2026-04-05', 'Mild',     'Mild rash'),
(10, 11, 103, '2025-09-01', 'Mild',     'Nausea'),
(11, 12, 111, '2026-10-28', 'Moderate', 'INR 4.2, bruising');
