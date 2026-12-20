IF DB_ID(N'BankBranchDB') IS NULL
    CREATE DATABASE BankBranchDB;
GO

USE BankBranchDB;
GO

IF OBJECT_ID(N'dbo.Account', N'U') IS NOT NULL DROP TABLE dbo.Account;
IF OBJECT_ID(N'dbo.RelationshipManager', N'U') IS NOT NULL DROP TABLE dbo.RelationshipManager;
IF OBJECT_ID(N'dbo.AccountType', N'U') IS NOT NULL DROP TABLE dbo.AccountType;
IF OBJECT_ID(N'dbo.Branch', N'U') IS NOT NULL DROP TABLE dbo.Branch;
IF OBJECT_ID(N'dbo.Customer', N'U') IS NOT NULL DROP TABLE dbo.Customer;
GO

CREATE TABLE dbo.Customer
(
    CustomerID INT IDENTITY(1,1) CONSTRAINT PK_Customer PRIMARY KEY,
    CustomerName NVARCHAR(100) NOT NULL,
    AddressLine NVARCHAR(200) NOT NULL,
    City NVARCHAR(80) NOT NULL,
    PostalCode NVARCHAR(12) NOT NULL,
    Phone NVARCHAR(20) NOT NULL,
    Email NVARCHAR(150) NOT NULL CONSTRAINT UQ_Customer_Email UNIQUE
);

CREATE TABLE dbo.Branch
(
    BranchID INT IDENTITY(1,1) CONSTRAINT PK_Branch PRIMARY KEY,
    BranchCode VARCHAR(10) NOT NULL CONSTRAINT UQ_Branch_BranchCode UNIQUE,
    BranchName NVARCHAR(100) NOT NULL,
    City NVARCHAR(80) NOT NULL
);

CREATE TABLE dbo.RelationshipManager
(
    ManagerID INT IDENTITY(1,1) CONSTRAINT PK_RelationshipManager PRIMARY KEY,
    EmployeeCode VARCHAR(15) NOT NULL CONSTRAINT UQ_Manager_EmployeeCode UNIQUE,
    ManagerName NVARCHAR(100) NOT NULL,
    Phone NVARCHAR(20) NOT NULL,
    BranchID INT NOT NULL,
    CONSTRAINT FK_Manager_Branch FOREIGN KEY (BranchID)
        REFERENCES dbo.Branch(BranchID) ON DELETE NO ACTION ON UPDATE CASCADE
);

CREATE TABLE dbo.AccountType
(
    AccountTypeID INT IDENTITY(1,1) CONSTRAINT PK_AccountType PRIMARY KEY,
    AccountTypeName NVARCHAR(40) NOT NULL CONSTRAINT UQ_AccountType_Name UNIQUE,
    Description NVARCHAR(200) NULL
);

CREATE TABLE dbo.Account
(
    AccountID INT IDENTITY(1,1) CONSTRAINT PK_Account PRIMARY KEY,
    AccountNumber VARCHAR(20) NOT NULL CONSTRAINT UQ_Account_AccountNumber UNIQUE,
    CustomerID INT NOT NULL,
    AccountTypeID INT NOT NULL,
    BranchID INT NOT NULL,
    ManagerID INT NULL,
    Balance DECIMAL(18,2) NOT NULL CONSTRAINT DF_Account_Balance DEFAULT (0),
    OpenedDate DATE NOT NULL CONSTRAINT DF_Account_OpenedDate DEFAULT (CONVERT(date, GETDATE())),
    CONSTRAINT CK_Account_Balance_NonNegative CHECK (Balance >= 0),
    CONSTRAINT FK_Account_Customer FOREIGN KEY (CustomerID)
        REFERENCES dbo.Customer(CustomerID) ON DELETE NO ACTION ON UPDATE CASCADE,
    CONSTRAINT FK_Account_AccountType FOREIGN KEY (AccountTypeID)
        REFERENCES dbo.AccountType(AccountTypeID) ON DELETE NO ACTION ON UPDATE CASCADE,
    CONSTRAINT FK_Account_Branch FOREIGN KEY (BranchID)
        REFERENCES dbo.Branch(BranchID) ON DELETE NO ACTION ON UPDATE CASCADE,
    CONSTRAINT FK_Account_Manager FOREIGN KEY (ManagerID)
        REFERENCES dbo.RelationshipManager(ManagerID) ON DELETE SET NULL ON UPDATE CASCADE
);
GO

-- The balance CHECK is applied to every account, including savings accounts.
-- This prevents negative balances consistently and avoids a cross-table CHECK,
-- which SQL Server does not support.
