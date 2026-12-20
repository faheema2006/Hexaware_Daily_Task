USE RetailInventoryDB;
GO

INSERT INTO Category (CategoryName) VALUES
(N'Electronics'), (N'Home Appliances'), (N'Furniture'), (N'Stationery'),
(N'Sports'), (N'Clothing'), (N'Books'), (N'Toys'), (N'Kitchen'), (N'Beauty');

INSERT INTO Supplier (SupplierName, SupplierPhone) VALUES
(N'Alpha Distributors', '9876500001'),
(N'Bright Supply Co', '9876500002'),
(N'Central Traders', '9876500003'),
(N'Delta Wholesale', '9876500004'),
(N'Evergreen Supplies', '9876500005'),
(N'FastTrack Imports', '9876500006'),
(N'Global Goods', '9876500007'),
(N'Harbor Suppliers', '9876500008'),
(N'Ideal Merchants', '9876500009'),
(N'Jupiter Supply', '9876500010');

INSERT INTO Warehouse (WarehouseName) VALUES
(N'North Warehouse'), (N'South Warehouse'), (N'East Warehouse'),
(N'West Warehouse'), (N'Central Warehouse'), (N'City Warehouse'),
(N'Airport Warehouse'), (N'Port Warehouse'), (N'Industrial Warehouse'),
(N'Backup Warehouse');

INSERT INTO Product (SKU, ProductName, CategoryID, SupplierID) VALUES
('SKU-001', N'Wireless Mouse', 1, 1),
('SKU-002', N'LED Desk Lamp', 2, 2),
('SKU-003', N'Office Chair', 3, 3),
('SKU-004', N'Notebook Pack', 4, 4),
('SKU-005', N'Football', 5, 5),
('SKU-006', N'Cotton T-Shirt', 6, 6),
('SKU-007', N'Database Basics', 7, 7),
('SKU-008', N'Building Blocks', 8, 8),
('SKU-009', N'Cookware Set', 9, 9),
('SKU-010', N'Hand Cream', 10, 10);

INSERT INTO Inventory (ProductID, WarehouseID, Quantity, ReorderLevel) VALUES
(1, 1, 45, 10),
(2, 2, 30, 8),
(3, 3, 18, 5),
(4, 4, 120, 20),
(5, 5, 25, 7),
(6, 6, 60, 12),
(7, 7, 35, 6),
(8, 8, 50, 10),
(9, 9, 15, 4),
(10, 10, 40, 8);
GO

PRINT 'Seed data inserted.';
GO

-- Four deliberately failing inserts. TRY/CATCH allows the script to continue.
BEGIN TRY
    INSERT INTO Product (SKU, ProductName, CategoryID, SupplierID)
    VALUES ('SKU-001', N'Duplicate SKU Item', 1, 1);
END TRY
BEGIN CATCH
    PRINT 'Expected failure - duplicate key: ' + ERROR_MESSAGE();
END CATCH;
GO

BEGIN TRY
    INSERT INTO Product (SKU, ProductName, CategoryID, SupplierID)
    VALUES ('SKU-011', N'Invalid Category Item', 999, 1);
END TRY
BEGIN CATCH
    PRINT 'Expected failure - missing parent: ' + ERROR_MESSAGE();
END CATCH;
GO

BEGIN TRY
    INSERT INTO Inventory (ProductID, WarehouseID, Quantity, ReorderLevel)
    VALUES (1, 2, -5, 5);
END TRY
BEGIN CATCH
    PRINT 'Expected failure - negative quantity: ' + ERROR_MESSAGE();
END CATCH;
GO

BEGIN TRY
    INSERT INTO Supplier (SupplierName, SupplierPhone)
    VALUES (NULL, '9876599999');
END TRY
BEGIN CATCH
    PRINT 'Expected failure - NULL mandatory column: ' + ERROR_MESSAGE();
END CATCH;
GO

-- Update a supplier phone number: view before and after.
SELECT SupplierID, SupplierName, SupplierPhone
FROM Supplier
WHERE SupplierID = 1;

UPDATE Supplier
SET SupplierPhone = '9000012345'
WHERE SupplierID = 1;

SELECT SupplierID, SupplierName, SupplierPhone
FROM Supplier
WHERE SupplierID = 1;
GO

-- Delete discontinued SKU-010: view before and after.
SELECT p.SKU, p.ProductName, i.WarehouseID, i.Quantity
FROM Product AS p
LEFT JOIN Inventory AS i ON i.ProductID = p.ProductID
WHERE p.SKU = 'SKU-010';

DELETE FROM Product
WHERE SKU = 'SKU-010';

SELECT p.SKU, p.ProductName, i.WarehouseID, i.Quantity
FROM Product AS p
LEFT JOIN Inventory AS i ON i.ProductID = p.ProductID
WHERE p.SKU = 'SKU-010';
GO

-- Row counts for verification.
SELECT 'Category' AS TableName, COUNT(*) AS RowCount FROM Category
UNION ALL SELECT 'Supplier', COUNT(*) FROM Supplier
UNION ALL SELECT 'Warehouse', COUNT(*) FROM Warehouse
UNION ALL SELECT 'Product', COUNT(*) FROM Product
UNION ALL SELECT 'Inventory', COUNT(*) FROM Inventory;
GO
