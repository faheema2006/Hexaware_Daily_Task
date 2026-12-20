
USE HospitalPatientRecordsDB;
GO

INSERT INTO dbo.Patient
(PatientNumber, FirstName, LastName, DateOfBirth, Phone, AddressLine, City, insurance_id)
VALUES
('PAT1001', 'Anita', 'Rao', '1988-04-12', '9876501001', '12 Lake Road', 'Chennai', 'INS-A101'),
('PAT1002', 'Rahul', 'Menon', '1975-09-23', '9876501002', '8 Park Street', 'Coimbatore', 'INS-B202'),
('PAT1003', 'Meera', 'Iyer', '1996-01-05', '9876501003', '41 Temple Road', 'Madurai', NULL),
('PAT1004', 'Arun', 'Kumar', '2001-11-18', '9876501004', '6 Hill View', 'Tirunelveli', 'INS-D404'),
('PAT1005', 'Sara', 'Joseph', '1969-07-30', '9876501005', '22 Market Road', 'Trichy', NULL);
GO

INSERT INTO dbo.HospitalDepartment (DepartmentName, Location)
VALUES
('Cardiology', 'Block A'),
('Orthopedics', 'Block B'),
('Neurology', 'Block C');
GO

INSERT INTO dbo.Doctor
(DoctorNumber, FirstName, LastName, DepartmentID, Specialization)
VALUES
('DOC201', 'Kavitha', 'Sharma', 1, 'Cardiology'),
('DOC202', 'Vijay', 'Nair', 2, 'Orthopedics'),
('DOC203', 'Priya', 'Das', 3, 'Neurology'),
('DOC204', 'Suresh', 'Reddy', 1, 'Interventional Cardiology');
GO

INSERT INTO dbo.Visit
(PatientID, DoctorID, VisitDate, Diagnosis, Prescription, ClinicalNoteSummary, Status)
VALUES
(1, 1, '2026-11-03', 'Hypertension', 'Amlodipine as prescribed', 'Blood pressure review', 'Completed'),
(2, 2, '2026-11-12', 'Knee pain', 'Rest and prescribed medicine', 'Pain after walking', 'Open'),
(3, 3, '2026-12-02', 'Migraine', 'Prescribed migraine medication', 'Recurring headache assessment', 'Completed'),
(4, 1, '2026-12-08', 'Chest discomfort', 'Further tests advised', 'ECG review requested', 'Open'),
(5, 4, '2026-10-19', 'Arrhythmia', 'Follow-up medication', 'Heart rhythm monitoring', 'Completed'),
(1, 4, '2026-12-15', 'Palpitations', 'Review after investigations', 'Follow-up visit', 'Open');
GO

INSERT INTO dbo.Billing
(VisitID, InvoiceNumber, BillAmount, PaymentStatus)
VALUES
(1, 'INV5001', 850.00, 'Paid'),
(2, 'INV5002', 1200.00, 'Pending'),
(3, 'INV5003', 950.00, 'Paid'),
(4, 'INV5004', 1750.00, 'Pending'),
(5, 'INV5005', 2100.00, 'Partially Paid'),
(6, 'INV5006', 600.00, 'Pending');
GO

UPDATE dbo.Patient
SET Phone = '9876501999'
WHERE PatientNumber = 'PAT1003';

DELETE FROM dbo.Billing
WHERE InvoiceNumber = 'INV5006';
GO

SELECT DISTINCT
    p.PatientID,
    p.PatientNumber,
    p.FirstName,
    p.LastName,
    v.VisitDate
FROM dbo.Patient p
INNER JOIN dbo.Visit v
ON p.PatientID = v.PatientID
WHERE v.VisitDate >= '2026-12-01'
AND v.VisitDate < '2027-01-01'
ORDER BY v.VisitDate;

SELECT
    d.DoctorID,
    d.DoctorNumber,
    d.FirstName,
    d.LastName,
    h.DepartmentName
FROM dbo.Doctor d
INNER JOIN dbo.HospitalDepartment h
ON d.DepartmentID = h.DepartmentID
WHERE h.DepartmentName LIKE '%Cardio%';
GO
