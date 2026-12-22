-- 1. Total call minutes per plan
SELECT
    p.plan_id,
    p.plan_name,
    ROUND(SUM(cr.duration_minutes), 2) AS total_call_minutes
FROM plans p
JOIN subscribers s ON s.plan_id = p.plan_id
JOIN call_records cr ON cr.subscriber_id = s.subscriber_id
GROUP BY p.plan_id, p.plan_name
ORDER BY total_call_minutes DESC;

-- 2. Subscribers exceeding their data limit
SELECT
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name,
    p.data_limit_gb,
    SUM(cr.data_used_gb) AS total_data_used_gb
FROM subscribers s
JOIN plans p ON p.plan_id = s.plan_id
JOIN call_records cr ON cr.subscriber_id = s.subscriber_id
GROUP BY
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name,
    p.data_limit_gb
HAVING SUM(cr.data_used_gb) > p.data_limit_gb
ORDER BY total_data_used_gb DESC;

-- 3. Month-wise revenue
SELECT
    YEAR(invoice_date) AS invoice_year,
    MONTH(invoice_date) AS invoice_month,
    FORMAT(invoice_date, 'yyyy-MM') AS invoice_month_label,
    ROUND(SUM(total_amount), 2) AS monthly_revenue
FROM invoices
WHERE payment_status = 'Paid'
GROUP BY
    YEAR(invoice_date),
    MONTH(invoice_date),
    FORMAT(invoice_date, 'yyyy-MM')
ORDER BY invoice_year, invoice_month;

-- 4. Invoices overdue by more than 15 days
SELECT
    invoice_id,
    CONCAT('INV-', RIGHT(CONCAT('000000', invoice_number), 6))
        AS formatted_invoice_number,
    subscriber_id,
    invoice_date,
    due_date,
    total_amount,
    DATEDIFF(DAY, due_date, CAST(GETDATE() AS DATE))
        AS overdue_days,
    CASE
        WHEN payment_status = 'Paid' THEN 'Paid'
        WHEN due_date < CAST(GETDATE() AS DATE) THEN 'Overdue'
        ELSE 'Not Due'
    END AS due_date_status
FROM invoices
WHERE payment_status <> 'Paid'
  AND due_date < DATEADD(DAY, -15, CAST(GETDATE() AS DATE))
ORDER BY overdue_days DESC;

-- 5. Subscribers with no usage
SELECT
    s.subscriber_id,
    s.subscriber_name,
    p.plan_name
FROM subscribers s
JOIN plans p ON p.plan_id = s.plan_id
LEFT JOIN call_records cr ON cr.subscriber_id = s.subscriber_id
WHERE cr.call_id IS NULL
ORDER BY s.subscriber_id;

-- 6. Average revenue per user (ARPU) by circle
SELECT
    c.circle_id,
    c.circle_name,
    ROUND(
        SUM(i.total_amount) /
        NULLIF(COUNT(DISTINCT s.subscriber_id), 0),
        2
    ) AS arpu
FROM circles c
JOIN subscribers s ON s.circle_id = c.circle_id
LEFT JOIN invoices i
    ON i.subscriber_id = s.subscriber_id
   AND i.payment_status = 'Paid'
GROUP BY c.circle_id, c.circle_name
ORDER BY arpu DESC;

-- 7. Plan popularity
SELECT
    p.plan_id,
    p.plan_name,
    COUNT(s.subscriber_id) AS subscriber_count
FROM plans p
LEFT JOIN subscribers s ON s.plan_id = p.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscriber_count DESC;

-- 8. Top 10 data consumers
SELECT TOP (10)
    s.subscriber_id,
    s.subscriber_name,
    ROUND(SUM(cr.data_used_gb), 2) AS total_data_used_gb
FROM subscribers s
JOIN call_records cr ON cr.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY total_data_used_gb DESC;

-- 9. Demonstrating NULL effect on SUM and AVG
-- LEFT JOIN retains subscribers who have no usage rows.
SELECT
    s.subscriber_id,
    s.subscriber_name,
    COUNT(*) AS joined_row_count,
    COUNT(cr.data_used_gb) AS non_null_usage_count,
    SUM(cr.data_used_gb) AS total_data_used,
    AVG(cr.data_used_gb) AS average_data_used
FROM subscribers s
LEFT JOIN call_records cr ON cr.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.subscriber_name
ORDER BY s.subscriber_id;

-- 10. Overall NULL behavior comparison
SELECT
    COUNT(*) AS total_rows,
    COUNT(data_used_gb) AS non_null_usage_rows,
    SUM(data_used_gb) AS total_usage,
    AVG(data_used_gb) AS average_usage
FROM call_records;
