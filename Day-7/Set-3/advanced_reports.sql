SELECT
    p.product_id,
    p.product_name,
    SUM(si.quantity) AS total_sold,
    COALESCE(SUM(r.return_quantity), 0) AS total_returned,
    ROUND(
        COALESCE(SUM(r.return_quantity), 0) * 100.0 /
        NULLIF(SUM(si.quantity), 0), 2
    ) AS return_rate
FROM products p
INNER JOIN sale_items si ON p.product_id = si.product_id
LEFT JOIN returns r ON si.sale_item_id = r.sale_item_id
GROUP BY p.product_id, p.product_name
HAVING COALESCE(SUM(r.return_quantity), 0) * 100.0 /
       NULLIF(SUM(si.quantity), 0) > 10;
SELECT DISTINCT
    c.customer_id,
    c.customer_name
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
INNER JOIN sale_items si ON s.sale_id = si.sale_id
INNER JOIN returns r ON si.sale_item_id = r.sale_item_id
WHERE NOT EXISTS (
    SELECT 1
    FROM refunds rf
    WHERE rf.return_id = r.return_id
);
SELECT
    st.store_id,
    st.store_name,
    SUM(rf.refund_amount) AS total_refund
FROM stores st
INNER JOIN sales s ON st.store_id = s.store_id
INNER JOIN sale_items si ON s.sale_id = si.sale_id
INNER JOIN returns r ON si.sale_item_id = r.sale_item_id
INNER JOIN refunds rf ON r.return_id = rf.return_id
WHERE rf.refund_status = 'Completed'
GROUP BY st.store_id, st.store_name
ORDER BY total_refund DESC;
SELECT
    e.employee_id,
    e.employee_name,
    m.employee_name AS manager_name,
    st.store_name
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id
LEFT JOIN stores st ON e.store_id = st.store_id;
SELECT
    st.store_id,
    st.store_name
FROM stores st
LEFT JOIN sales s ON st.store_id = s.store_id
LEFT JOIN sale_items si ON s.sale_id = si.sale_id
LEFT JOIN returns r ON si.sale_item_id = r.sale_item_id
WHERE r.return_id IS NULL;
SELECT
    p.product_id,
    p.product_name,
    SUM(rf.refund_amount) AS total_refund
FROM products p
INNER JOIN sale_items si ON p.product_id = si.product_id
INNER JOIN returns r ON si.sale_item_id = r.sale_item_id
INNER JOIN refunds rf ON r.return_id = rf.return_id
WHERE rf.refund_status = 'Completed'
GROUP BY p.product_id, p.product_name
ORDER BY total_refund DESC;
SELECT
    YEAR(return_date) AS return_year,
    MONTH(return_date) AS return_month,
    COUNT(*) AS total_returns
FROM returns
GROUP BY YEAR(return_date), MONTH(return_date)
ORDER BY return_year, return_month;
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(r.return_id) AS total_returns
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
INNER JOIN sale_items si ON s.sale_id = si.sale_id
INNER JOIN returns r ON si.sale_item_id = r.sale_item_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(r.return_id) > 2;
SELECT
    p.product_id,
    p.product_name
FROM products p
WHERE p.product_id NOT IN (
    SELECT DISTINCT si.product_id
    FROM sale_items si
    INNER JOIN returns r ON si.sale_item_id = r.sale_item_id
    WHERE si.product_id IS NOT NULL
);
SELECT
    r.return_id,
    c.customer_name,
    p.product_name,
    st.store_name,
    r.return_date,
    r.return_quantity,
    r.return_reason
FROM returns r
INNER JOIN sale_items si ON r.sale_item_id = si.sale_item_id
INNER JOIN sales s ON si.sale_id = s.sale_id
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN products p ON si.product_id = p.product_id
INNER JOIN stores st ON s.store_id = st.store_id;
SELECT
    customer_id,
    customer_name
FROM customers
WHERE customer_id IN (
    SELECT s.customer_id
    FROM sales s
    INNER JOIN sale_items si ON s.sale_id = si.sale_id
    INNER JOIN returns r ON si.sale_item_id = r.sale_item_id
);
SELECT
    product_id,
    product_name
FROM products
WHERE product_id NOT IN (
    SELECT si.product_id
    FROM sale_items si
    LEFT JOIN returns r ON si.sale_item_id = r.sale_item_id
    WHERE r.return_id IS NULL
);
SELECT
    p.product_id,
    p.product_name
FROM products p
WHERE NOT EXISTS (
    SELECT 1
    FROM sale_items si
    INNER JOIN returns r ON si.sale_item_id = r.sale_item_id
    WHERE si.product_id = p.product_id
);
WITH StoreRefunds AS (
    SELECT
        st.store_id,
        st.store_name,
        st.region,
        COALESCE(SUM(
            CASE WHEN rf.refund_status = 'Completed'
                 THEN rf.refund_amount ELSE 0 END
        ), 0) AS total_refund
    FROM stores st
    LEFT JOIN sales s ON st.store_id = s.store_id
    LEFT JOIN sale_items si ON s.sale_id = si.sale_id
    LEFT JOIN returns r ON si.sale_item_id = r.sale_item_id
    LEFT JOIN refunds rf ON r.return_id = rf.return_id
    GROUP BY st.store_id, st.store_name, st.region
)
SELECT
    sr.store_id,
    sr.store_name,
    sr.region,
    sr.total_refund
FROM StoreRefunds sr
WHERE sr.total_refund > ANY (
    SELECT other.total_refund
    FROM StoreRefunds other
    WHERE other.region = sr.region
      AND other.store_id <> sr.store_id
);
WITH StoreRefunds AS (
    SELECT
        st.store_id,
        st.store_name,
        st.region,
        COALESCE(SUM(
            CASE WHEN rf.refund_status = 'Completed'
                 THEN rf.refund_amount ELSE 0 END
        ), 0) AS total_refund
    FROM stores st
    LEFT JOIN sales s ON st.store_id = s.store_id
    LEFT JOIN sale_items si ON s.sale_id = si.sale_id
    LEFT JOIN returns r ON si.sale_item_id = r.sale_item_id
    LEFT JOIN refunds rf ON r.return_id = rf.return_id
    GROUP BY st.store_id, st.store_name, st.region
)
SELECT
    sr.store_id,
    sr.store_name,
    sr.region,
    sr.total_refund
FROM StoreRefunds sr
WHERE sr.total_refund > ALL (
    SELECT other.total_refund
    FROM StoreRefunds other
    WHERE other.region = sr.region
      AND other.store_id <> sr.store_id
);
SELECT
    p.product_id,
    p.product_name
FROM products p
WHERE p.product_id IN (
    SELECT si.product_id
    FROM sale_items si
    INNER JOIN returns r ON si.sale_item_id = r.sale_item_id
    INNER JOIN refunds rf ON r.return_id = rf.return_id
    WHERE rf.refund_status = 'Completed'
    GROUP BY si.product_id
    HAVING SUM(rf.refund_amount) > (
        SELECT AVG(product_refund)
        FROM (
            SELECT SUM(rf2.refund_amount) AS product_refund
            FROM sale_items si2
            INNER JOIN returns r2 ON si2.sale_item_id = r2.sale_item_id
            INNER JOIN refunds rf2 ON r2.return_id = rf2.return_id
            WHERE rf2.refund_status = 'Completed'
            GROUP BY si2.product_id
        ) AS ProductRefunds
    )
);
SELECT
    st.store_id,
    st.store_name,
    st.region
FROM stores st
WHERE (
    SELECT COALESCE(SUM(rf.refund_amount), 0)
    FROM sales s
    INNER JOIN sale_items si ON s.sale_id = si.sale_id
    INNER JOIN returns r ON si.sale_item_id = r.sale_item_id
    INNER JOIN refunds rf ON r.return_id = rf.return_id
    WHERE s.store_id = st.store_id
      AND rf.refund_status = 'Completed'
) > (
    SELECT AVG(region_store_refund)
    FROM (
        SELECT
            st2.store_id,
            COALESCE(SUM(
                CASE WHEN rf2.refund_status = 'Completed'
                     THEN rf2.refund_amount ELSE 0 END
            ), 0) AS region_store_refund
        FROM stores st2
        LEFT JOIN sales s2 ON st2.store_id = s2.store_id
        LEFT JOIN sale_items si2 ON s2.sale_id = si2.sale_id
        LEFT JOIN returns r2 ON si2.sale_item_id = r2.sale_item_id
        LEFT JOIN refunds rf2 ON r2.return_id = rf2.return_id
        WHERE st2.region = st.region
        GROUP BY st2.store_id
    ) AS RegionRefunds
);