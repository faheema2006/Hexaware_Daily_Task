USE BankBranchDB;
GO
IF OBJECT_ID(N'dbo.IdentityActionTest', N'U') IS NOT NULL
    DROP TABLE dbo.IdentityActionTest;
GO  
CREATE TABLE dbo.IdentityActionTest
(
    TestID INT IDENTITY(1,1) PRIMARY KEY,
    TestValue VARCHAR(30) NOT NULL
);
GO
INSERT INTO dbo.IdentityActionTest (TestValue) VALUES ('Delete A'), ('Delete B'), ('Delete C');
SELECT 'Before DELETE' AS Stage, * FROM dbo.IdentityActionTest;
DELETE FROM dbo.IdentityActionTest WHERE TestID = 2;
INSERT INTO dbo.IdentityActionTest (TestValue) VALUES ('After DELETE');
SELECT 'After DELETE and INSERT' AS Stage, * FROM dbo.IdentityActionTest;
TRUNCATE TABLE dbo.IdentityActionTest;
INSERT INTO dbo.IdentityActionTest (TestValue) VALUES ('After TRUNCATE');
SELECT 'After TRUNCATE and INSERT' AS Stage, * FROM dbo.IdentityActionTest;
INSERT INTO dbo.IdentityActionTest (TestValue) VALUES ('Keep this row');
BEGIN TRANSACTION;
TRUNCATE TABLE dbo.IdentityActionTest;
ROLLBACK TRANSACTION;
SELECT 'After ROLLBACK of TRUNCATE' AS Stage, * FROM dbo.IdentityActionTest;
BEGIN TRANSACTION;
DROP TABLE dbo.IdentityActionTest;
ROLLBACK TRANSACTION;
SELECT 'After ROLLBACK of DROP' AS Stage, * FROM dbo.IdentityActionTest;
GO