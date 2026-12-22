/*
Set 1 - Retail Sales Reporting
SQL Server 2025 compatible
Assumed schema:
customers(customer_id, customer_name, city, created_at)
products(product_id, product_name, category)
orders(order_id, customer_id, order_date, order_total)
order_items(order_item_id, order_id, product_id, quantity, unit_price)
payments(payment_id, order_id, payment_date, amount, payment_status)

Revenue is calculated as quantity * unit_price from order_items.
If your database stores a different column name, update it consistently.
*/

-- 1. Top 5 products by revenue
SELECT TOP (5)
    p.product_id,
    p.product_name,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM products AS p
INNER JOIN order_items AS oi ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_revenue DESC;

-- 2. Month-wise sales
SELECT
    YEAR(o.order_date) AS sales_year,
    MONTH(o.order_date) AS sales_month,
    FORMAT(o.order_date, 'yyyy-MM') AS sales_month_label,
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS monthly_sales
FROM orders AS o
INNER JOIN order_items AS oi ON oi.order_id = o.order_id
GROUP BY YEAR(o.order_date), MONTH(o.order_date), FORMAT(o.order_date, 'yyyy-MM')
ORDER BY sales_year, sales_month;

-- 3. Customers with more than three orders (HAVING)
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(o.order_id) AS order_count
FROM customers AS c
INNER JOIN orders AS o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(o.order_id) > 3
ORDER BY order_count DESC;

-- 4. Average basket value per city
-- Each order is treated as one basket; its value is calculated from order items.
WITH OrderBaskets AS (
    SELECT
        o.order_id,
        c.city,
        SUM(oi.quantity * oi.unit_price) AS basket_value
    FROM orders AS o
    INNER JOIN customers AS c ON c.customer_id = o.customer_id
    INNER JOIN order_items AS oi ON oi.order_id = o.order_id
    GROUP BY o.order_id, c.city
)
SELECT
    city,
    ROUND(AVG(CAST(basket_value AS DECIMAL(18, 2))), 2) AS average_basket_value
FROM OrderBaskets
GROUP BY city
ORDER BY average_basket_value DESC;

-- 5. Orders without payment (LEFT JOIN)
-- An order is treated as unpaid when no matching payment row exists.
SELECT
    o.order_id,
    o.customer_id,
    o.order_date,
    o.order_total
FROM orders AS o
LEFT JOIN payments AS pay ON pay.order_id = o.order_id
WHERE pay.payment_id IS NULL
ORDER BY o.order_date, o.order_id;

-- 6. Customers with no orders
SELECT
    c.customer_id,
    c.customer_name,
    c.city
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_name;

-- 7. Product-category revenue share
WITH CategoryRevenue AS (
    SELECT
        p.category,
        SUM(oi.quantity * oi.unit_price) AS category_revenue
    FROM products AS p
    INNER JOIN order_items AS oi ON oi.product_id = p.product_id
    GROUP BY p.category
),
TotalRevenue AS (
    SELECT SUM(category_revenue) AS all_revenue
    FROM CategoryRevenue
)
SELECT
    cr.category,
    ROUND(cr.category_revenue, 2) AS category_revenue,
    ROUND(100.0 * cr.category_revenue / NULLIF(tr.all_revenue, 0), 2) AS revenue_share_percent
FROM CategoryRevenue AS cr
CROSS JOIN TotalRevenue AS tr
ORDER BY revenue_share_percent DESC;

-- 8. Day with the highest sales
WITH DailySales AS (
    SELECT
        CAST(o.order_date AS DATE) AS sales_day,
        SUM(oi.quantity * oi.unit_price) AS daily_revenue
    FROM orders AS o
    INNER JOIN order_items AS oi ON oi.order_id = o.order_id
    GROUP BY CAST(o.order_date AS DATE)
)
SELECT TOP (1) WITH TIES
    sales_day,
    ROUND(daily_revenue, 2) AS daily_revenue
FROM DailySales
ORDER BY daily_revenue DESC;

-- 9. Customer-friendly output using UPPER, CONCAT, DATEDIFF, FORMAT and ROUND
SELECT
    c.customer_id,
    UPPER(c.customer_name) AS customer_name_upper,
    CONCAT(c.customer_name, ' - ', c.city) AS customer_city_label,
    FORMAT(c.created_at, 'dd-MMM-yyyy') AS customer_since,
    DATEDIFF(DAY, c.created_at, GETDATE()) AS customer_age_days,
    ROUND(COALESCE(SUM(o.order_total), 0), 2) AS lifetime_order_value
FROM customers AS c
LEFT JOIN orders AS o ON o.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, c.city, c.created_at
ORDER BY c.customer_name;

-- 10. NULL behaviour: COUNT(*), COUNT(column), AVG
-- Example: orders.order_total may contain NULL.
SELECT
    COUNT(*) AS all_order_rows,
    COUNT(order_total) AS orders_with_non_null_total,
    AVG(order_total) AS average_non_null_order_total
FROM orders;

-- Optional row-level illustration of NULL handling
SELECT
    order_id,
    order_total,
    CASE
        WHEN order_total IS NULL THEN 'Order total is missing'
        ELSE 'Order total is available'
    END AS total_status
FROM orders
ORDER BY order_id;
