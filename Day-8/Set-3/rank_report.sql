SELECT
    p.product_id,
    p.product_name,
    p.category_id,
    p.stock_quantity
FROM products p
WHERE p.stock_quantity < (
    SELECT AVG(p2.stock_quantity * 1.0)
    FROM products p2
    WHERE p2.category_id = p.category_id
);
WITH ProductSales AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category_id,
        SUM(oi.quantity) AS total_quantity_sold,
        SUM(oi.quantity * oi.unit_price) AS total_sales
    FROM products p
    INNER JOIN order_items oi
        ON p.product_id = oi.product_id
    INNER JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status IN ('Paid', 'Completed')
    GROUP BY
        p.product_id,
        p.product_name,
        p.category_id
),
RankedProducts AS (
    SELECT
        product_id,
        product_name,
        category_id,
        total_quantity_sold,
        total_sales,
        ROW_NUMBER() OVER (
            PARTITION BY category_id
            ORDER BY total_sales DESC, product_id
        ) AS sales_rank
    FROM ProductSales
)
SELECT
    product_id,
    product_name,
    category_id,
    total_quantity_sold,
    total_sales,
    sales_rank
FROM RankedProducts
WHERE sales_rank <= 3
ORDER BY category_id, sales_rank;
WITH MonthlySales AS (
    SELECT
        oi.product_id,
        p.product_name,
        YEAR(o.order_date) AS sales_year,
        MONTH(o.order_date) AS sales_month,
        SUM(oi.quantity * oi.unit_price) AS monthly_sales
    FROM order_items oi
    INNER JOIN orders o
        ON oi.order_id = o.order_id
    INNER JOIN products p
        ON oi.product_id = p.product_id
    WHERE o.order_status IN ('Paid', 'Completed')
    GROUP BY
        oi.product_id,
        p.product_name,
        YEAR(o.order_date),
        MONTH(o.order_date)
),
SalesComparison AS (
    SELECT
        product_id,
        product_name,
        sales_year,
        sales_month,
        monthly_sales,
        LAG(monthly_sales) OVER (
            PARTITION BY product_id
            ORDER BY sales_year, sales_month
        ) AS previous_month_sales,
        LEAD(monthly_sales) OVER (
            PARTITION BY product_id
            ORDER BY sales_year, sales_month
        ) AS next_month_sales
    FROM MonthlySales
)
SELECT
    product_id,
    product_name,
    sales_year,
    sales_month,
    monthly_sales,
    previous_month_sales,
    monthly_sales - previous_month_sales AS change_from_previous_month,
    next_month_sales,
    next_month_sales - monthly_sales AS change_to_next_month
FROM SalesComparison
ORDER BY product_id, sales_year, sales_month;