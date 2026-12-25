CREATE OR ALTER VIEW vw_order_summary
AS
SELECT
    o.order_id,
    o.order_number,
    c.customer_id,
    c.customer_name,
    o.order_date,
    o.order_status,
    SUM(oi.quantity) AS total_quantity,
    SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o
INNER JOIN customers c
    ON o.customer_id = c.customer_id
INNER JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY
    o.order_id,
    o.order_number,
    c.customer_id,
    c.customer_name,
    o.order_date,
    o.order_status;
GO
SELECT * FROM vw_order_summary;
GO
CREATE OR ALTER VIEW vw_low_stock
AS
SELECT
    product_id,
    product_name,
    stock_quantity,
    reorder_level
FROM products
WHERE stock_quantity <= reorder_level;
GO
SELECT * FROM vw_low_stock;
GO
CREATE OR ALTER VIEW vw_available_products
AS
SELECT
    product_id,
    product_name,
    selling_price,
    stock_quantity
FROM products
WHERE stock_quantity > 0
WITH CHECK OPTION;
GO
INSERT INTO vw_available_products
(
    product_id,
    product_name,
    selling_price,
    stock_quantity
)
VALUES
(
    901,
    'Wireless Mouse',
    750.00,
    20
);
GO
UPDATE vw_available_products
SET stock_quantity = 15
WHERE product_id = 901;
GO