CREATE OR ALTER VIEW dbo.vw_prepaid_subscribers
AS
SELECT
    subscriber_id,
    subscriber_name,
    mobile_number,
    balance,
    plan_id,
    validity_end_date
FROM subscribers
WHERE subscriber_type = 'Prepaid';
GO
SELECT *
FROM dbo.vw_prepaid_subscribers;
GO
CREATE OR ALTER VIEW dbo.vw_recharge_summary
AS
SELECT
    s.subscriber_id,
    s.subscriber_name,
    COUNT(r.recharge_id) AS total_recharges,
    COALESCE(SUM(r.recharge_amount), 0) AS total_recharge_amount,
    MAX(r.recharge_date) AS last_recharge_date
FROM subscribers s
LEFT JOIN recharge_history r
    ON s.subscriber_id = r.subscriber_id
WHERE s.subscriber_type = 'Prepaid'
GROUP BY
    s.subscriber_id,
    s.subscriber_name;
GO
SELECT *
FROM dbo.vw_recharge_summary;
GO
CREATE OR ALTER VIEW dbo.vw_prepaid_only
AS
SELECT
    subscriber_id,
    subscriber_name,
    mobile_number,
    balance,
    plan_id
FROM subscribers
WHERE subscriber_type = 'Prepaid'
WITH CHECK OPTION;
GO
SELECT *
FROM dbo.vw_prepaid_only;
GO