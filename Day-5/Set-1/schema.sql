CREATE DATABASE RetailInventoryDB;
GO

USE RetailInventoryDB;
GO

CREATE TABLE Category (
    CategoryID INT IDENTITY(1,1) CONSTRAINT PK_Category PRIMARY KEY,
    CategoryName NVARCHAR(80) NOT NULL CONSTRAINT UQ_Category_CategoryName UNIQUE
);

CREATE TABLE Supplier (
    SupplierID INT IDENTITY(1,1) CONSTRAINT PK_Supplier PRIMARY KEY,
    SupplierName NVARCHAR(120) NOT NULL,
    SupplierPhone VARCHAR(20) NOT NULL CONSTRAINT UQ_Supplier_SupplierPhone UNIQUE
);

CREATE TABLE Warehouse (
    WarehouseID INT IDENTITY(1,1) CONSTRAINT PK_Warehouse PRIMARY KEY,
    WarehouseName NVARCHAR(100) NOT NULL CONSTRAINT UQ_Warehouse_WarehouseName UNIQUE
);

CREATE TABLE Product (
    ProductID INT IDENTITY(1,1) CONSTRAINT PK_Product PRIMARY KEY,
    SKU VARCHAR(30) NOT NULL CONSTRAINT UQ_Product_SKU UNIQUE,
    ProductName NVARCHAR(150) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT NOT NULL,
    CONSTRAINT FK_Product_Category FOREIGN KEY (CategoryID)
        REFERENCES Category(CategoryID) ON UPDATE CASCADE ON DELETE NO ACTION,
    CONSTRAINT FK_Product_Supplier FOREIGN KEY (SupplierID)
        REFERENCES Supplier(SupplierID) ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE Inventory (
    ProductID INT NOT NULL,
    WarehouseID INT NOT NULL,
    Quantity INT NOT NULL CONSTRAINT DF_Inventory_Quantity DEFAULT (0),
    ReorderLevel INT NOT NULL CONSTRAINT DF_Inventory_ReorderLevel DEFAULT (5),
    CONSTRAINT PK_Inventory PRIMARY KEY (ProductID, WarehouseID),
    CONSTRAINT CK_Inventory_Quantity CHECK (Quantity >= 0),
    CONSTRAINT CK_Inventory_ReorderLevel CHECK (ReorderLevel >= 0),
    CONSTRAINT FK_Inventory_Product FOREIGN KEY (ProductID)
        REFERENCES Product(ProductID) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT FK_Inventory_Warehouse FOREIGN KEY (WarehouseID)
        REFERENCES Warehouse(WarehouseID) ON UPDATE CASCADE ON DELETE NO ACTION
);
GO
