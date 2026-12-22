
-- Set 2: Insurance Policy Reporting
-- Assumed tables and columns:
-- customers(customer_id, customer_name, date_of_birth)
-- products(product_id, product_name)
-- agents(agent_id, agent_name)
-- policies(policy_id, policy_number, customer_id, product_id, agent_id,
--          start_date, expiry_date, annual_premium, policy_status)
-- premiums(premium_id, policy_id, amount_paid, payment_date, payment_status)
-- claims(claim_id, policy_id, claim_amount, claim_status, claim_date,
--        settlement_date, damage_category)

-- 1. Policies expiring in the next 30 days
SELECT p.policy_id, CONCAT('****', RIGHT(p.policy_number, 4)) AS masked_policy_number,
       c.customer_name, pr.product_name, p.expiry_date,
       DATEDIFF(DAY, CAST(GETDATE() AS DATE), p.expiry_date) AS days_until_expiry
FROM policies p
JOIN customers c ON c.customer_id = p.customer_id
JOIN products pr ON pr.product_id = p.product_id
WHERE p.expiry_date >= CAST(GETDATE() AS DATE)
  AND p.expiry_date < DATEADD(DAY, 31, CAST(GETDATE() AS DATE))
ORDER BY p.expiry_date;

-- 2. Premium collected per product
SELECT pr.product_id, pr.product_name,
       ROUND(SUM(pm.amount_paid), 2) AS premium_collected
FROM products pr
JOIN policies p ON p.product_id = pr.product_id
JOIN premiums pm ON pm.policy_id = p.policy_id
WHERE pm.payment_status = 'Collected'
GROUP BY pr.product_id, pr.product_name
ORDER BY premium_collected DESC;

-- 3. Customers with more than one active policy
SELECT c.customer_id, c.customer_name,
       COUNT(p.policy_id) AS active_policy_count
FROM customers c
JOIN policies p ON p.customer_id = c.customer_id
WHERE p.policy_status = 'Active'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(p.policy_id) > 1
ORDER BY active_policy_count DESC;

-- 4. Claim ratio per product
WITH ProductClaims AS (
    SELECT p.product_id, SUM(cl.claim_amount) AS total_claim_amount
    FROM policies p
    JOIN claims cl ON cl.policy_id = p.policy_id
    GROUP BY p.product_id
),
ProductPremiums AS (
    SELECT p.product_id, SUM(pm.amount_paid) AS total_premium
    FROM policies p
    JOIN premiums pm ON pm.policy_id = p.policy_id
    WHERE pm.payment_status = 'Collected'
    GROUP BY p.product_id
)
SELECT pr.product_id, pr.product_name,
       ROUND(COALESCE(pc.total_claim_amount, 0), 2) AS total_claim_amount,
       ROUND(COALESCE(pp.total_premium, 0), 2) AS total_premium,
       ROUND(100.0 * COALESCE(pc.total_claim_amount, 0) /
             NULLIF(pp.total_premium, 0), 2) AS claim_ratio_percent
FROM products pr
LEFT JOIN ProductClaims pc ON pc.product_id = pr.product_id
LEFT JOIN ProductPremiums pp ON pp.product_id = pr.product_id
ORDER BY claim_ratio_percent DESC;

-- 5. Policies without claims
SELECT p.policy_id, CONCAT('****', RIGHT(p.policy_number, 4)) AS masked_policy_number,
       c.customer_name, pr.product_name, p.policy_status
FROM policies p
JOIN customers c ON c.customer_id = p.customer_id
JOIN products pr ON pr.product_id = p.product_id
LEFT JOIN claims cl ON cl.policy_id = p.policy_id
WHERE cl.claim_id IS NULL
ORDER BY p.policy_id;

-- 6. Average premium by customer age band
WITH CustomerAge AS (
    SELECT c.customer_id,
           CASE
               WHEN DATEADD(YEAR, DATEDIFF(YEAR, c.date_of_birth, GETDATE()),
                            c.date_of_birth) > GETDATE()
               THEN DATEDIFF(YEAR, c.date_of_birth, GETDATE()) - 1
               ELSE DATEDIFF(YEAR, c.date_of_birth, GETDATE())
           END AS age
    FROM customers c
)
SELECT
    CASE
        WHEN ca.age < 25 THEN 'Under 25'
        WHEN ca.age BETWEEN 25 AND 34 THEN '25-34'
        WHEN ca.age BETWEEN 35 AND 44 THEN '35-44'
        WHEN ca.age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55 and above'
    END AS age_band,
    ROUND(AVG(CAST(p.annual_premium AS DECIMAL(18, 2))), 2) AS average_premium,
    COUNT(p.policy_id) AS policy_count
FROM policies p
JOIN CustomerAge ca ON ca.customer_id = p.customer_id
GROUP BY
    CASE
        WHEN ca.age < 25 THEN 'Under 25'
        WHEN ca.age BETWEEN 25 AND 34 THEN '25-34'
        WHEN ca.age BETWEEN 35 AND 44 THEN '35-44'
        WHEN ca.age BETWEEN 45 AND 54 THEN '45-54'
        ELSE '55 and above'
    END
ORDER BY age_band;

-- 7. Monthly new policies
SELECT YEAR(start_date) AS policy_year,
       MONTH(start_date) AS policy_month,
       FORMAT(start_date, 'yyyy-MM') AS policy_month_label,
       COUNT(*) AS new_policy_count
FROM policies
GROUP BY YEAR(start_date), MONTH(start_date), FORMAT(start_date, 'yyyy-MM')
ORDER BY policy_year, policy_month;

-- 8. Top 5 agents by collected premium
SELECT TOP (5) a.agent_id, a.agent_name,
       ROUND(SUM(pm.amount_paid), 2) AS premium_collected
FROM agents a
JOIN policies p ON p.agent_id = a.agent_id
JOIN premiums pm ON pm.policy_id = p.policy_id
WHERE pm.payment_status = 'Collected'
GROUP BY a.agent_id, a.agent_name
ORDER BY premium_collected DESC;

-- WHERE filters rows; HAVING filters grouped results
SELECT c.customer_id, c.customer_name,
       COUNT(p.policy_id) AS active_policy_count
FROM customers c
JOIN policies p ON p.customer_id = c.customer_id
WHERE p.policy_status = 'Active'
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(p.policy_id) > 1;

-- Policy age band and masked policy number
SELECT p.policy_id,
       CONCAT('****', RIGHT(p.policy_number, 4)) AS masked_policy_number,
       p.start_date,
       DATEDIFF(DAY, p.start_date, CAST(GETDATE() AS DATE)) AS policy_age_days,
       CASE
           WHEN DATEDIFF(DAY, p.start_date, CAST(GETDATE() AS DATE)) < 365
               THEN 'Less than 1 year'
           WHEN DATEDIFF(DAY, p.start_date, CAST(GETDATE() AS DATE)) < 1095
               THEN '1-2 years'
           WHEN DATEDIFF(DAY, p.start_date, CAST(GETDATE() AS DATE)) < 1825
               THEN '3-4 years'
           ELSE '5 years or more'
       END AS policy_age_band
FROM policies p
ORDER BY p.policy_id;
