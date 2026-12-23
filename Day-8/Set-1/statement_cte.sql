DECLARE @AccountID INT = 101;
DECLARE @StartDate DATE = '2026-12-01';
DECLARE @EndDate DATE = '2026-12-31';
WITH TransactionDetails AS (
    SELECT
        transaction_id,
        from_account_id AS account_id,
        transaction_date,
        amount,
        'Debit' AS transaction_type,
        -amount AS signed_amount
    FROM account_transactions
    WHERE from_account_id = @AccountID
      AND transaction_date < DATEADD(DAY, 1, @EndDate)
    UNION ALL
    SELECT
        transaction_id,
        to_account_id AS account_id,
        transaction_date,
        amount,
        'Credit' AS transaction_type,
        amount AS signed_amount
    FROM account_transactions
    WHERE to_account_id = @AccountID
      AND transaction_date < DATEADD(DAY, 1, @EndDate)
),
RunningBalance AS (
    SELECT
        td.transaction_id,
        td.account_id,
        td.transaction_date,
        td.transaction_type,
        td.amount,
        a.opening_balance +
        SUM(td.signed_amount) OVER (
            PARTITION BY td.account_id
            ORDER BY td.transaction_date, td.transaction_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS current_balance
    FROM TransactionDetails td
    INNER JOIN accounts a
        ON td.account_id = a.account_id
),
MonthlyStatement AS (
    SELECT
        transaction_id,
        account_id,
        transaction_date,
        transaction_type,
        amount,
        current_balance,
        ROW_NUMBER() OVER (
            ORDER BY transaction_date, transaction_id
        ) AS transaction_number,
        LAG(current_balance) OVER (
            ORDER BY transaction_date, transaction_id
        ) AS previous_balance
    FROM RunningBalance
    WHERE transaction_date >= @StartDate
      AND transaction_date < DATEADD(DAY, 1, @EndDate)
)
SELECT
    transaction_number,
    transaction_id,
    account_id,
    transaction_date,
    transaction_type,
    amount,
    previous_balance,
    current_balance
FROM MonthlyStatement
ORDER BY transaction_date, transaction_id;