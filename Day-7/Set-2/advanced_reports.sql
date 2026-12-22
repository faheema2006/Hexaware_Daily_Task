SELECT
    l.loan_id,
    c.customer_name,
    b.branch_name,
    COUNT(li.instalment_id) AS overdue_instalments
FROM loans l
INNER JOIN customers c ON c.customer_id = l.customer_id
INNER JOIN branches b ON b.branch_id = l.branch_id
INNER JOIN loan_instalments li ON li.loan_id = l.loan_id
WHERE li.due_date < CAST(GETDATE() AS DATE)
AND li.payment_status <> 'Paid'
GROUP BY l.loan_id, c.customer_name, b.branch_name
HAVING COUNT(li.instalment_id) > 3
ORDER BY overdue_instalments DESC;
SELECT
    c.customer_id,
    c.customer_name,
    COUNT(DISTINCT l.branch_id) AS branch_count
FROM customers c
INNER JOIN loans l ON l.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 1;
SELECT DISTINCT
    g.customer_id AS guarantor_customer_id,
    c.customer_name,
    l.loan_id AS borrower_loan_id
FROM guarantors g
INNER JOIN customers c ON c.customer_id = g.customer_id
INNER JOIN loans l ON l.customer_id = g.customer_id;
SELECT
    b.branch_id,
    b.branch_name
FROM branches b
LEFT JOIN loans l ON l.branch_id = b.branch_id
WHERE l.loan_id IS NULL;
SELECT
    c.customer_id,
    c.customer_name,
    SUM(l.loan_amount) AS total_loan_exposure
FROM customers c
INNER JOIN loans l ON l.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY total_loan_exposure DESC;
SELECT
    c.customer_id,
    c.customer_name,
    l.branch_id,
    SUM(l.loan_amount) AS total_loan_exposure
FROM customers c
INNER JOIN loans l ON l.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name, l.branch_id
HAVING SUM(l.loan_amount) > (
    SELECT AVG(customer_exposure)
    FROM (
        SELECT SUM(l2.loan_amount) AS customer_exposure
        FROM loans l2
        WHERE l2.branch_id = l.branch_id
        GROUP BY l2.customer_id
    ) AS BranchExposure
);
SELECT
    c.customer_id,
    c.customer_name,
    l.loan_id
FROM customers c
INNER JOIN loans l ON l.customer_id = c.customer_id
WHERE EXISTS (
    SELECT 1
    FROM loans l2
    WHERE l2.customer_id = c.customer_id
)
AND NOT EXISTS (
    SELECT 1
    FROM repayments r
    WHERE r.loan_id = l.loan_id
    AND r.repayment_date >= DATEADD(DAY, -60, GETDATE())
);
SELECT
    b.branch_id,
    b.branch_name,
    MAX(l.loan_amount) AS highest_loan
FROM branches b
INNER JOIN loans l ON l.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name
HAVING MAX(l.loan_amount) > (
    SELECT AVG(branch_maximum)
    FROM (
        SELECT MAX(loan_amount) AS branch_maximum
        FROM loans
        GROUP BY branch_id
    ) AS BranchMaximums
);
SELECT
    l.loan_id,
    c.customer_name,
    b.branch_name,
    l.loan_amount,
    l.loan_status
FROM loans l
INNER JOIN customers c ON c.customer_id = l.customer_id
INNER JOIN branches b ON b.branch_id = l.branch_id;
SELECT
    c.customer_id,
    c.customer_name
FROM customers c
LEFT JOIN loans l ON l.customer_id = c.customer_id
WHERE l.loan_id IS NULL;
SELECT
    c.customer_id,
    c.customer_name,
    SUM(l.loan_amount) AS total_exposure
FROM customers c
INNER JOIN loans l ON l.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(l.loan_amount) > (
    SELECT AVG(customer_exposure)
    FROM (
        SELECT SUM(loan_amount) AS customer_exposure
        FROM loans
        GROUP BY customer_id
    ) AS CustomerExposure
);
SELECT
    l.loan_id,
    c.customer_name,
    r.repayment_date,
    r.amount_paid
FROM loans l
INNER JOIN customers c ON c.customer_id = l.customer_id
LEFT JOIN repayments r ON r.loan_id = l.loan_id
WHERE r.repayment_date = (
    SELECT MAX(r2.repayment_date)
    FROM repayments r2
    WHERE r2.loan_id = l.loan_id
);