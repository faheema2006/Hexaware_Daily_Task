USE BankBranchDB;
GO

-- Run this script in SSMS. It uses only a separate test table.
IF OBJECT_ID(N'dbo.IdentityActionTest', N'U') IS NOT NULL
    DROP TABLE dbo.IdentityActionTest;
GO

CREATE TABLE dbo.IdentityActionTest
(
    TestID INT IDENTITY(1,1) PRIMARY KEY,
    TestValue VARCHAR(30) NOT NULL
);
GO

-- DELETE: removes selected rows; identity is not reset.
INSERT INTO dbo.IdentityActionTest (TestValue) VALUES ('Delete A'), ('Delete B'), ('Delete C');
SELECT 'Before DELETE' AS Stage, * FROM dbo.IdentityActionTest;
DELETE FROM dbo.IdentityActionTest WHERE TestID = 2;
INSERT INTO dbo.IdentityActionTest (TestValue) VALUES ('After DELETE');
SELECT 'After DELETE and INSERT' AS Stage, * FROM dbo.IdentityActionTest;
-- New row receives TestID 4; deleted identity 2 is not reused.

-- TRUNCATE: removes all rows and resets identity to its seed.
TRUNCATE TABLE dbo.IdentityActionTest;
INSERT INTO dbo.IdentityActionTest (TestValue) VALUES ('After TRUNCATE');
SELECT 'After TRUNCATE and INSERT' AS Stage, * FROM dbo.IdentityActionTest;
-- New row receives TestID 1.

-- TRUNCATE can be rolled back inside an explicit transaction in SQL Server.
INSERT INTO dbo.IdentityActionTest (TestValue) VALUES ('Keep this row');
BEGIN TRANSACTION;
TRUNCATE TABLE dbo.IdentityActionTest;
ROLLBACK TRANSACTION;
SELECT 'After ROLLBACK of TRUNCATE' AS Stage, * FROM dbo.IdentityActionTest;
-- The row is restored and the identity state is rolled back as well.

-- DROP: removes the table definition and its data. It can be rolled back
-- inside an explicit transaction in SQL Server.
BEGIN TRANSACTION;
DROP TABLE dbo.IdentityActionTest;
ROLLBACK TRANSACTION;
SELECT 'After ROLLBACK of DROP' AS Stage, * FROM dbo.IdentityActionTest;
-- The table and its data are restored.

-- Final cleanup is optional. Uncomment to remove the test table.
-- DROP TABLE dbo.IdentityActionTest;
GO
