# Retail Inventory Management System

## 1. 3NF design

- Category(CategoryID, CategoryName)
- Supplier(SupplierID, SupplierName, SupplierPhone)
- Warehouse(WarehouseID, WarehouseName)
- Product(ProductID, SKU, ProductName, CategoryID, SupplierID)
- Inventory(ProductID, WarehouseID, Quantity, ReorderLevel)

Each table stores facts about one entity or relationship. Non-key attributes depend on the key, the whole key, and nothing but the key. Inventory uses the composite key (ProductID, WarehouseID), allowing one SKU to be stocked in multiple warehouses.

## 2. Anomalies in the original spreadsheet

- Insert anomaly: a supplier or warehouse cannot be recorded until a product row exists; supplier details have to be repeated.
- Update anomaly: changing a supplier phone requires changing every spreadsheet row for that supplier; missed rows create inconsistent phone numbers.
- Delete anomaly: deleting the last product row for a supplier can also erase the only stored copy of that supplier's details.

## 3. Referential actions

- Product to Category and Supplier: ON UPDATE CASCADE, ON DELETE NO ACTION. A category or supplier cannot be deleted while products reference it.
- Inventory to Product: ON UPDATE CASCADE, ON DELETE CASCADE. Deleting a product automatically removes its inventory rows.
- Inventory to Warehouse: ON UPDATE CASCADE, ON DELETE NO ACTION. A warehouse cannot be deleted while inventory refers to it.

## 4. MongoDB decision

- Product reviews belong in MongoDB because review text and optional tags can vary and are naturally document-shaped.
- Search activity belongs in MongoDB because events can have changing metadata and are commonly written as flexible event documents.

## 5. SQL Server vs MongoDB operations

| Purpose | SQL Server | MongoDB |
|---|---|---|
| Create structure | CREATE DATABASE / CREATE TABLE | db.createCollection() |
| Add records | INSERT INTO | insertMany() |
| Read records | SELECT ... WHERE | find() |
| Modify records | UPDATE ... WHERE | updateOne() |
| Remove records | DELETE ... WHERE | deleteOne() |
| Enforce data rules | PK, FK, UNIQUE, CHECK, NOT NULL, DEFAULT | $jsonSchema validator |
| Relationships | Foreign keys and joins | Embedded documents or application-managed references |

## 6. Files

- schema.sql: database and normalized table definitions.
- seed_data.sql: sample data, four caught constraint failures, update/delete demonstrations, and row counts.
- collections.js: MongoDB validator and CRUD operations.
- er_diagram.mmd: Mermaid ER diagram source.
