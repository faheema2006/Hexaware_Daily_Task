DECLARE @FromAccount INT = 101;
DECLARE @ToAccount INT = 102;
DECLARE @Amount DECIMAL(18,2) = 500.00;
BEGIN TRY
    BEGIN TRAN;
    IF @Amount <= 0
        THROW 50001, 'Transfer amount must be greater than zero.', 1;
    IF @FromAccount = @ToAccount
        THROW 50002, 'Source and destination accounts must be different.', 1;
    IF NOT EXISTS (
        SELECT 1
        FROM accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = @FromAccount
          AND account_status = 'Active'
    )
        THROW 50003, 'Source account is not active or does not exist.', 1;
    IF NOT EXISTS (
        SELECT 1
        FROM accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = @ToAccount
          AND account_status = 'Active'
    )
        THROW 50004, 'Destination account is not active or does not exist.', 1;
    IF (
        SELECT balance
        FROM accounts
        WHERE account_id = @FromAccount
    ) < @Amount
        THROW 50005, 'Insufficient account balance.', 1;
    UPDATE accounts
    SET balance = balance - @Amount
    WHERE account_id = @FromAccount;
    UPDATE accounts
    SET balance = balance + @Amount
    WHERE account_id = @ToAccount;
    INSERT INTO account_transactions
    (
        from_account_id,
        to_account_id,
        amount,
        transaction_type,
        transaction_date
    )
    VALUES
    (
        @FromAccount,
        @ToAccount,
        @Amount,
        'Transfer',
        GETDATE()
    );
    COMMIT;
    PRINT 'Transfer completed successfully.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK;
    THROW;
END CATCH;
DECLARE @SourceAccount INT = 101;
DECLARE @DestinationAccount INT = 102;
DECLARE @TransferAmount DECIMAL(18,2) = 300.00;
SELECT
    account_id,
    balance AS balance_before
INTO #BeforeTransfer
FROM accounts
WHERE account_id IN (@SourceAccount, @DestinationAccount);
BEGIN TRY
    BEGIN TRAN;
    UPDATE accounts
    SET balance = balance - @TransferAmount
    WHERE account_id = @SourceAccount
      AND account_status = 'Active'
      AND balance >= @TransferAmount;
    IF @@ROWCOUNT = 0
        THROW 50006, 'Debit failed. Check account status or balance.', 1;
    THROW 50007, 'Deliberate failure after debit.', 1;
    UPDATE accounts
    SET balance = balance + @TransferAmount
    WHERE account_id = @DestinationAccount;
    COMMIT;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK;
    PRINT ERROR_MESSAGE();
END CATCH;
SELECT
    b.account_id,
    b.balance_before,
    a.balance AS balance_after,
    CASE
        WHEN b.balance_before = a.balance
        THEN 'Rollback successful - balance unchanged'
        ELSE 'Balance changed'
    END AS rollback_result
FROM #BeforeTransfer b
INNER JOIN accounts a
    ON b.account_id = a.account_id;
DROP TABLE #BeforeTransfer;
DECLARE @Sender INT = 101;
DECLARE @Receiver INT = 102;
DECLARE @Transfer DECIMAL(18,2) = 200.00;
DECLARE @Fee DECIMAL(18,2) = 10.00;
DECLARE @TransactionID INT;
BEGIN TRY
    BEGIN TRAN;
    IF @Transfer <= 0
        THROW 50008, 'Invalid transfer amount.', 1;
    IF NOT EXISTS (
        SELECT 1
        FROM accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = @Sender
          AND account_status = 'Active'
          AND balance >= @Transfer
    )
        THROW 50009, 'Sender account is inactive or has insufficient balance.', 1;
    IF NOT EXISTS (
        SELECT 1
        FROM accounts WITH (UPDLOCK, HOLDLOCK)
        WHERE account_id = @Receiver
          AND account_status = 'Active'
    )
        THROW 50010, 'Receiver account is inactive or does not exist.', 1;
    IF @Sender = @Receiver
        THROW 50011, 'Accounts must be different.', 1;
    UPDATE accounts
    SET balance = balance - @Transfer
    WHERE account_id = @Sender;
    UPDATE accounts
    SET balance = balance + @Transfer
    WHERE account_id = @Receiver;
    INSERT INTO account_transactions
    (
        from_account_id,
        to_account_id,
        amount,
        transaction_type,
        transaction_date
    )
    VALUES
    (
        @Sender,
        @Receiver,
        @Transfer,
        'Transfer',
        GETDATE()
    );
    SET @TransactionID = SCOPE_IDENTITY();
    SAVE TRANSACTION FeePosting;
    BEGIN TRY
        INSERT INTO account_fees
        (
            account_id,
            transaction_id,
            fee_amount,
            fee_date
        )
        VALUES
        (
            @Sender,
            @TransactionID,
            @Fee,
            GETDATE()
        );
        THROW 50012, 'Deliberate fee-posting failure.', 1;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() = 1
            ROLLBACK TRANSACTION FeePosting;
        PRINT 'Fee posting failed. Fee step rolled back.';
        PRINT ERROR_MESSAGE();
    END CATCH;
    IF XACT_STATE() <> 1
        THROW 50013, 'Transfer transaction cannot continue.', 1;
    COMMIT;
    PRINT 'Transfer committed. Fee posting was rolled back.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK;
    THROW;
END CATCH;