CREATE OR ALTER VIEW vw_policy_due
AS
SELECT
    p.policy_id,
    p.policy_number,
    c.customer_id,
    c.customer_name,
    c.email,
    p.policy_type,
    p.expiry_date,
    p.policy_status
FROM policies p
INNER JOIN customers c
    ON p.customer_id = c.customer_id
WHERE p.expiry_date >= CAST(GETDATE() AS DATE)
  AND p.expiry_date <= DATEADD(DAY, 30, CAST(GETDATE() AS DATE))
  AND p.policy_status = 'Active';
GO
SELECT *
FROM vw_policy_due
ORDER BY expiry_date;
GO