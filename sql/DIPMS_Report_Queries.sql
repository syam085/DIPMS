-- ===========================================
-- DIPMS REPORT QUERIES (WITH OUTPUTS)
-- ===========================================



-- ===========================================
-- QUERY 1: Patient Medication History
-- ===========================================
SELECT 
    p.PatientID,
    p.Patient_Name,
    d.DrugName,
    pr.StartDate,
    pr.EndDate,
    d.DosageForm
FROM Patient p
JOIN Prescription pr ON p.PatientID = pr.PatientID
JOIN Drug d ON pr.DrugID = d.DrugID
ORDER BY p.PatientID, pr.StartDate;

-- Output:
-- +-----------+--------------------+---------------+---------------------+---------------------+------------+
-- | PatientID | Patient_Name       | DrugName      | StartDate           | EndDate             | DosageForm |
-- +-----------+--------------------+---------------+---------------------+---------------------+------------+
-- |         1 | Cristiano Ronaldo  | Amoxicillin   | 2025-01-01 00:00:00 | 2025-01-10 00:00:00 | Tablet     |
-- |         1 | Cristiano Ronaldo  | Azithromycin  | 2025-02-10 00:00:00 | 2025-02-20 00:00:00 | Tablet     |
-- |         2 | Virat Kohli        | Ibuprofen     | 2025-01-05 00:00:00 | 2025-01-15 00:00:00 | Capsule    |
-- |         2 | Virat Kohli        | Acetaminophen | 2025-03-01 00:00:00 | 2025-03-07 00:00:00 | Tablet     |
-- |         3 | Rohit Sharma       | Metformin     | 2025-01-10 00:00:00 | 2025-02-10 00:00:00 | Tablet     |
-- |         3 | Rohit Sharma       | Albuterol     | 2025-03-05 00:00:00 | 2025-03-20 00:00:00 | Inhaler    |
-- |         4 | Kobe Bryant        | Lisinopril    | 2025-02-01 00:00:00 | 2025-02-20 00:00:00 | Tablet     |
-- |         5 | Stephen Curry      | Atorvastatin  | 2025-02-05 00:00:00 | 2025-02-25 00:00:00 | Syrup      |
-- |         6 | Michael Schumacher | Loratadine    | 2025-01-18 00:00:00 | 2025-02-05 00:00:00 | Tablet     |
-- |         7 | Lewis Hamilton     | Omeprazole    | 2025-02-01 00:00:00 | 2025-02-15 00:00:00 | Capsule    |
-- +-----------+--------------------+---------------+---------------------+---------------------+------------+



-- ===========================================
-- QUERY 2: High-Risk Patient Identification
-- ===========================================
SELECT 
    ae.PatientID,
    p.Patient_Name,
    COUNT(*) AS SeriousEventCount
FROM Adverse_Effects ae
JOIN Patient p ON ae.PatientID = p.PatientID
WHERE ae.Severity IN ('Moderate', 'Severe')
GROUP BY ae.PatientID
HAVING COUNT(*) >= 2;

-- Output:
-- Empty set (0.001 sec)



-- ===========================================
-- QUERY 3: Prescription Volume per Physician
-- ===========================================
SELECT 
    ph.PhysicianID,
    ph.PhysicianName,
    ph.Speciality,
    COUNT(pr.PrescriptionID) AS TotalPrescriptions
FROM Physician ph
LEFT JOIN Prescription pr ON ph.PhysicianID = pr.PhysicianID
GROUP BY ph.PhysicianID
ORDER BY TotalPrescriptions DESC;

-- Output:
-- +-------------+--------------------+-------------------------+--------------------+
-- | PhysicianID | PhysicianName      | Speciality              | TotalPrescriptions |
-- +-------------+--------------------+-------------------------+--------------------+
-- |           1 | Dr. Meredith Grey  | General Surgery         |                  2 |
-- |           2 | Dr. Derek Shepherd | Neurosurgery            |                  2 |
-- |           3 | Dr. Miranda Bailey | General Surgery / Chief |                  2 |
-- |           4 | Dr. Alex Karev     | Pediatrics              |                  2 |
-- |           5 | Dr. Cristina Yang  | Cardiothoracic Surgery  |                  2 |
-- +-------------+--------------------+-------------------------+--------------------+



-- ===========================================
-- QUERY 4: Most Prescribed Drugs per Physician
-- ===========================================
SELECT
    ph.PhysicianID,
    ph.PhysicianName,
    d.DrugName,
    COUNT(*) AS TimesPrescribed
FROM Prescription pr
JOIN Physician ph ON pr.PhysicianID = ph.PhysicianID
JOIN Drug d ON pr.DrugID = d.DrugID
GROUP BY ph.PhysicianID, d.DrugID
ORDER BY ph.PhysicianID, TimesPrescribed DESC;

-- Output:
-- +-------------+--------------------+---------------+-----------------+
-- | PhysicianID | PhysicianName      | DrugName      | TimesPrescribed |
-- +-------------+--------------------+---------------+-----------------+
-- |           1 | Dr. Meredith Grey  | Amoxicillin   |               1 |
-- |           1 | Dr. Meredith Grey  | Loratadine    |               1 |
-- |           2 | Dr. Derek Shepherd | Ibuprofen     |               1 |
-- |           2 | Dr. Derek Shepherd | Omeprazole    |               1 |
-- |           3 | Dr. Miranda Bailey | Metformin     |               1 |
-- |           3 | Dr. Miranda Bailey | Azithromycin  |               1 |
-- |           4 | Dr. Alex Karev     | Lisinopril    |               1 |
-- |           4 | Dr. Alex Karev     | Acetaminophen |               1 |
-- |           5 | Dr. Cristina Yang  | Atorvastatin  |               1 |
-- |           5 | Dr. Cristina Yang  | Albuterol     |               1 |
-- +-------------+--------------------+---------------+-----------------+



-- ===========================================
-- QUERY 5: Physician Drug Interaction Alerts
-- ===========================================
SELECT
    ph.PhysicianID,
    ph.PhysicianName,
    COUNT(*) AS RiskyInteractions
FROM Physician ph
JOIN Prescription pr1 ON ph.PhysicianID = pr1.PhysicianID
JOIN Prescription pr2 ON ph.PhysicianID = pr2.PhysicianID
    AND pr1.PatientID = pr2.PatientID
    AND pr1.PrescriptionID < pr2.PrescriptionID
JOIN Drug_Interaction di 
    ON (di.Drug1_ID = pr1.DrugID AND di.Drug2_ID = pr2.DrugID)
    OR (di.Drug2_ID = pr1.DrugID AND di.Drug1_ID = pr2.DrugID)
GROUP BY ph.PhysicianID
ORDER BY RiskyInteractions DESC;

-- Output:
-- Empty set (0.011 sec)



-- ===========================================
-- QUERY 6: Adverse Events by Drug Severity
-- ===========================================
SELECT
    d.DrugID,
    d.DrugName,
    ae.Severity,
    COUNT(*) AS EventCount
FROM Adverse_Effects ae
JOIN Drug d ON ae.DrugID = d.DrugID
GROUP BY d.DrugID, ae.Severity
ORDER BY d.DrugID;

-- Output:
-- +--------+---------------+----------+------------+
-- | DrugID | DrugName      | Severity | EventCount |
-- +--------+---------------+----------+------------+
-- |    101 | Amoxicillin   | Mild     |          1 |
-- |    102 | Ibuprofen     | Low      |          1 |
-- |    103 | Metformin     | Mild     |          1 |
-- |    104 | Lisinopril    | Severe   |          1 |
-- |    105 | Atorvastatin  | Mild     |          1 |
-- |    106 | Loratadine    | Severe   |          1 |
-- |    107 | Omeprazole    | Low      |          1 |
-- |    108 | Azithromycin  | Severe   |          1 |
-- |    109 | Acetaminophen | Severe   |          1 |
-- |    110 | Albuterol     | Mild     |          1 |
-- +--------+---------------+----------+------------+



-- ===========================================
-- QUERY 7: Frequent Drug Interaction Pairs
-- ===========================================
SELECT
    d1.DrugName AS Drug_A,
    d2.DrugName AS Drug_B,
    di.Severity,
    COUNT(*) AS Frequency
FROM Drug_Interaction di
JOIN Drug d1 ON di.Drug1_ID = d1.DrugID
JOIN Drug d2 ON di.Drug2_ID = d2.DrugID
GROUP BY di.Drug1_ID, di.Drug2_ID, di.Severity
HAVING COUNT(*) > 1
ORDER BY Frequency DESC;

-- Output:
-- Empty set (0.002 sec)



-- ===========================================
-- QUERY 8: Prescription Summary by Patient
-- ===========================================
SELECT
    p.PatientID,
    p.Patient_Name,
    COUNT(pr.PrescriptionID) AS TotalPrescriptions
FROM Patient p
JOIN Prescription pr ON p.PatientID = pr.PatientID
GROUP BY p.PatientID
ORDER BY TotalPrescriptions DESC;

-- Output:
-- +-----------+--------------------+--------------------+
-- | PatientID | Patient_Name       | TotalPrescriptions |
-- +-----------+--------------------+--------------------+
-- |         1 | Cristiano Ronaldo  |                  2 |
-- |         2 | Virat Kohli        |                  2 |
-- |         3 | Rohit Sharma       |                  2 |
-- |         4 | Kobe Bryant        |                  1 |
-- |         5 | Stephen Curry      |                  1 |
-- |         6 | Michael Schumacher |                  1 |
-- |         7 | Lewis Hamilton     |                  1 |
-- +-----------+--------------------+--------------------+



-- ===========================================
-- QUERY 9: Monthly Prescription Volume
-- ===========================================
SELECT
    DATE_FORMAT(StartDate, '%Y-%m') AS Month,
    COUNT(*) AS PrescriptionCount
FROM Prescription
GROUP BY DATE_FORMAT(StartDate, '%Y-%m')
ORDER BY Month;

-- Output:
-- +---------+-------------------+
-- | Month   | PrescriptionCount |
-- +---------+-------------------+
-- | 2025-01 |                 4 |
-- | 2025-02 |                 4 |
-- | 2025-03 |                 2 |
-- +---------+-------------------+



-- ===========================================
-- QUERY 10: Estimated Prescription Cost Per Patient
-- ===========================================
SELECT
    pr.PatientID,
    COUNT(*) AS Total_Prescriptions,
    COUNT(*) * 25 AS Estimated_Total_Cost,
    (COUNT(*) * 25) / COUNT(*) AS Estimated_Avg_Cost
FROM Prescription pr
GROUP BY pr.PatientID;

-- Output:
-- +-----------+-----------------------+------------------------+----------------------+
-- | PatientID | Total_Prescriptions   | Estimated_Total_Cost   | Estimated_Avg_Cost   |
-- +-----------+-----------------------+------------------------+----------------------+
-- |         1 |                     2 |                     50 |               25.000 |
-- |         2 |                     2 |                     50 |               25.000 |
-- |         3 |                     2 |                     50 |               25.000 |
-- |         4 |                     1 |                     25 |               25.000 |
-- |         5 |                     1 |                     25 |               25.000 |
-- |         6 |                     1 |                     25 |               25.000 |
-- |         7 |                     1 |                     25 |               25.000 |
-- +-----------+-----------------------+------------------------+----------------------+

