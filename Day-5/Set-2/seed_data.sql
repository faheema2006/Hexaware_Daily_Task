USE BankBranchDB;
GO

INSERT INTO dbo.Customer (CustomerName, AddressLine, City, PostalCode, Phone, Email) VALUES
(N'Aarav Kumar', N'12 Lake Road', N'Chennai', '600001', '9000000001', 'aarav@example.com'),
(N'Diya Sharma', N'8 Green Street', N'Chennai', '600002', '9000000002', 'diya@example.com'),
(N'Rohan Patel', N'45 Market Road', N'Madurai', '625001', '9000000003', 'rohan@example.com'),
(N'Meera Iyer', N'21 Temple Street', N'Tirunelveli', '627001', '9000000004', 'meera@example.com'),
(N'Kabir Singh', N'7 Park Avenue', N'Coimbatore', '641001', '9000000005', 'kabir@example.com'),
(N'Ananya Das', N'19 River View', N'Chennai', '600003', '9000000006', 'ananya@example.com'),
(N'Vikram Rao', N'3 Station Road', N'Madurai', '625002', '9000000007', 'vikram@example.com'),
(N'Sara Joseph', N'16 Church Lane', N'Tirunelveli', '627002', '9000000008', 'sara@example.com'),
(N'Neil Thomas', N'28 Hill Road', N'Coimbatore', '641002', '9000000009', 'neil@example.com'),
(N'Pooja Nair', N'5 Garden Street', N'Chennai', '600004', '9000000010', 'pooja@example.com');

INSERT INTO dbo.Branch (BranchCode, BranchName, City) VALUES
('CHN001', N'Central Chennai Branch', N'Chennai'),
('MDU001', N'Madurai Main Branch', N'Madurai'),
('TNV001', N'Tirunelveli Branch', N'Tirunelveli'),
('CBE001', N'Coimbatore Branch', N'Coimbatore');

INSERT INTO dbo.RelationshipManager (EmployeeCode, ManagerName, Phone, BranchID)
SELECT v.EmployeeCode, v.ManagerName, v.Phone, b.BranchID
FROM (VALUES
    ('RM101', N'Kavitha Menon', '9100000001', 'CHN001'),
    ('RM102', N'Arjun Kumar', '9100000002', 'CHN001'),
    ('RM201', N'Priya Raj', '9100000003', 'MDU001'),
    ('RM301', N'Sanjay Das', '9100000004', 'TNV001'),
    ('RM401', N'Nisha Paul', '9100000005', 'CBE001')
) v(EmployeeCode, ManagerName, Phone, BranchCode)
JOIN dbo.Branch b ON b.BranchCode = v.BranchCode;

INSERT INTO dbo.AccountType (AccountTypeName, Description) VALUES
(N'Savings', N'Personal savings account'),
(N'Current', N'Business and current account'),
(N'Salary', N'Salary deposit account'),
(N'Fixed Deposit', N'Term deposit account');

INSERT INTO dbo.Account
    (AccountNumber, CustomerID, AccountTypeID, BranchID, ManagerID, Balance, OpenedDate)
SELECT v.AccountNumber, c.CustomerID, at.AccountTypeID, b.BranchID, rm.ManagerID, v.Balance, v.OpenedDate
FROM (VALUES
    ('100000000001', 'aarav@example.com', N'Savings', 'CHN001', 'RM101', 42500.00, CONVERT(date,'2026-10-05')),
    ('100000000002', 'diya@example.com', N'Current', 'CHN001', 'RM102', 87500.00, CONVERT(date,'2026-11-12')),
    ('100000000003', 'rohan@example.com', N'Savings', 'MDU001', 'RM201', 32000.00, CONVERT(date,'2026-09-20')),
    ('100000000004', 'meera@example.com', N'Salary', 'TNV001', 'RM301', 56000.00, CONVERT(date,'2026-10-18')),
    ('100000000005', 'kabir@example.com', N'Current', 'CBE001', 'RM401', 125000.00, CONVERT(date,'2026-08-25')),
    ('100000000006', 'ananya@example.com', N'Savings', 'CHN001', 'RM101', 18000.00, CONVERT(date,'2026-12-01')),
    ('100000000007', 'vikram@example.com', N'Fixed Deposit', 'MDU001', 'RM201', 200000.00, CONVERT(date,'2026-07-15')),
    ('100000000008', 'sara@example.com', N'Savings', 'TNV001', 'RM301', 67000.00, CONVERT(date,'2026-11-03')),
    ('100000000009', 'neil@example.com', N'Current', 'CBE001', 'RM401', 95000.00, CONVERT(date,'2026-09-30')),
    ('100000000010', 'pooja@example.com', N'Savings', 'CHN001', 'RM102', 27500.00, CONVERT(date,'2026-10-22')),
    ('100000000011', 'aarav@example.com', N'Fixed Deposit', 'CHN001', 'RM101', 150000.00, CONVERT(date,'2026-11-28')),
    ('100000000012', 'diya@example.com', N'Savings', 'CHN001', 'RM102', 41000.00, CONVERT(date,'2026-12-08'))
) v(AccountNumber, Email, AccountTypeName, BranchCode, EmployeeCode, Balance, OpenedDate)
JOIN dbo.Customer c ON c.Email = v.Email
JOIN dbo.AccountType at ON at.AccountTypeName = v.AccountTypeName
JOIN dbo.Branch b ON b.BranchCode = v.BranchCode
JOIN dbo.RelationshipManager rm ON rm.EmployeeCode = v.EmployeeCode;
GO

-- Sample SELECT statements using WHERE, AND, OR, IN and BETWEEN.
-- Example last completed calendar quarter: 1 July 2026 through 30 September 2026.
DECLARE @QuarterStart DATE = '2026-07-01';
DECLARE @QuarterEnd DATE = '2026-09-30';
DECLARE @BalanceThreshold DECIMAL(18,2) = 30000.00;

SELECT a.AccountNumber, c.CustomerName, at.AccountTypeName, b.BranchName,
       a.Balance, a.OpenedDate
FROM dbo.Account a
JOIN dbo.Customer c ON c.CustomerID = a.CustomerID
JOIN dbo.AccountType at ON at.AccountTypeID = a.AccountTypeID
JOIN dbo.Branch b ON b.BranchID = a.BranchID
WHERE a.OpenedDate BETWEEN @QuarterStart AND @QuarterEnd
  AND a.Balance > @BalanceThreshold;

SELECT AccountNumber, Balance, OpenedDate
FROM dbo.Account
WHERE Balance > 50000 AND AccountTypeID IN
      (SELECT AccountTypeID FROM dbo.AccountType WHERE AccountTypeName IN (N'Savings', N'Current'));

SELECT AccountNumber, Balance
FROM dbo.Account
WHERE Balance BETWEEN 25000 AND 60000
   OR AccountTypeID = (SELECT AccountTypeID FROM dbo.AccountType WHERE AccountTypeName = N'Fixed Deposit');

-- Sample update and delete using WHERE clauses.
UPDATE dbo.Customer
SET Phone = '9000000099'
WHERE Email = 'aarav@example.com';

SELECT * FROM dbo.Customer WHERE Email = 'aarav@example.com';

DELETE FROM dbo.Account
WHERE AccountNumber = '100000000012';

SELECT * FROM dbo.Account WHERE AccountNumber = '100000000012';
GO
