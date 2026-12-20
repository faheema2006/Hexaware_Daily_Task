
IF DB_ID(N'HospitalPatientRecordsDB') IS NULL
    CREATE DATABASE HospitalPatientRecordsDB;
GO

USE HospitalPatientRecordsDB;
GO

IF OBJECT_ID(N'dbo.Billing', N'U') IS NOT NULL DROP TABLE dbo.Billing;
IF OBJECT_ID(N'dbo.Visit', N'U') IS NOT NULL DROP TABLE dbo.Visit;
IF OBJECT_ID(N'dbo.Doctor', N'U') IS NOT NULL DROP TABLE dbo.Doctor;

IF OBJECT_ID(N'dbo.HospitalDepartment', N'U') IS NOT NULL
    DROP TABLE dbo.HospitalDepartment;

IF OBJECT_ID(N'dbo.Department', N'U') IS NOT NULL
    DROP TABLE dbo.Department;

IF OBJECT_ID(N'dbo.Patient', N'U') IS NOT NULL
    DROP TABLE dbo.Patient;
GO

CREATE TABLE dbo.Patient (
    PatientID INT IDENTITY(1,1) PRIMARY KEY,
    PatientNumber VARCHAR(20) NOT NULL UNIQUE,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DateOfBirth DATE NOT NULL,
    Phone VARCHAR(20),
    AddressLine VARCHAR(150) NOT NULL,
    City VARCHAR(60) NOT NULL
);
GO

CREATE TABLE dbo.Department (
    DepartmentID INT IDENTITY(1,1) PRIMARY KEY,
    DepartmentName VARCHAR(80) NOT NULL UNIQUE,
    Location VARCHAR(80)
);
GO

CREATE TABLE dbo.Doctor (
    DoctorID INT IDENTITY(1,1) PRIMARY KEY,
    DoctorNumber VARCHAR(20) NOT NULL UNIQUE,
    FirstName VARCHAR(50) NOT NULL,
    LastName VARCHAR(50) NOT NULL,
    DepartmentID INT NOT NULL,
    Specialization VARCHAR(80) NOT NULL,
    CONSTRAINT FK_Doctor_Department
        FOREIGN KEY (DepartmentID)
        REFERENCES dbo.Department(DepartmentID)
        ON DELETE NO ACTION ON UPDATE CASCADE
);
GO

CREATE TABLE dbo.Visit (
    VisitID INT IDENTITY(1,1) PRIMARY KEY,
    PatientID INT NOT NULL,
    DoctorID INT NOT NULL,
    VisitDate DATE NOT NULL,
    Diagnosis VARCHAR(250) NOT NULL,
    Prescription VARCHAR(500),
    ClinicalNoteSummary VARCHAR(500),
    Status VARCHAR(20) NOT NULL
        CONSTRAINT DF_Visit_Status DEFAULT ('Open'),

    CONSTRAINT FK_Visit_Patient
        FOREIGN KEY (PatientID)
        REFERENCES dbo.Patient(PatientID)
        ON DELETE NO ACTION ON UPDATE CASCADE,

    CONSTRAINT FK_Visit_Doctor
        FOREIGN KEY (DoctorID)
        REFERENCES dbo.Doctor(DoctorID)
        ON DELETE NO ACTION ON UPDATE CASCADE,

    CONSTRAINT CK_Visit_ValidDate
        CHECK (VisitDate >= '2000-01-01'
        AND VisitDate <= '2099-12-31'),

    CONSTRAINT CK_Visit_Status
        CHECK (Status IN ('Open', 'Completed', 'Cancelled'))
);
GO

CREATE TABLE dbo.Billing (
    BillingID INT IDENTITY(1,1) PRIMARY KEY,
    VisitID INT NOT NULL UNIQUE,
    InvoiceNumber VARCHAR(25) NOT NULL UNIQUE,
    BillAmount DECIMAL(10,2) NOT NULL,
    PaymentStatus VARCHAR(20) NOT NULL
        CONSTRAINT DF_Billing_PaymentStatus DEFAULT ('Pending'),

    CONSTRAINT FK_Billing_Visit
        FOREIGN KEY (VisitID)
        REFERENCES dbo.Visit(VisitID)
        ON DELETE NO ACTION ON UPDATE CASCADE,

    CONSTRAINT CK_Billing_NonNegative
        CHECK (BillAmount >= 0),

    CONSTRAINT CK_Billing_PaymentStatus
        CHECK (PaymentStatus IN ('Pending', 'Paid', 'Partially Paid'))
);
GO

EXEC sys.sp_rename
    N'dbo.Department',
    N'HospitalDepartment';
GO

ALTER TABLE dbo.Patient
ADD insurance_id VARCHAR(30) NULL;
GO

CREATE TABLE dbo.ConstraintDemo (
    DemoID INT IDENTITY(1,1) PRIMARY KEY,
    DemoValue INT NOT NULL,
    CONSTRAINT CK_ConstraintDemo_Positive
        CHECK (DemoValue > 0)
);
GO

ALTER TABLE dbo.ConstraintDemo
DROP CONSTRAINT CK_ConstraintDemo_Positive;
GO

DROP TABLE dbo.ConstraintDemo;
GO
