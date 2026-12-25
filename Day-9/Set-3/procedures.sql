CREATE OR ALTER PROCEDURE dbo.usp_Recharge
    @SubscriberID INT,
    @PlanID INT,
    @Amount DECIMAL(12,2),
    @NewBalance DECIMAL(12,2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        DECLARE @CurrentBalance DECIMAL(12,2);
        DECLARE @PlanAmount DECIMAL(12,2);
        DECLARE @PlanStatus VARCHAR(30);
        DECLARE @SubscriberType VARCHAR(30);
        IF @Amount <= 0
            THROW 50001, 'Recharge amount must be greater than zero.', 1;
        SELECT
            @CurrentBalance = balance,
            @SubscriberType = subscriber_type
        FROM subscribers WITH (UPDLOCK, HOLDLOCK)
        WHERE subscriber_id = @SubscriberID;
        IF @CurrentBalance IS NULL
            THROW 50002, 'Subscriber does not exist.', 1;
        IF @SubscriberType <> 'Prepaid'
            THROW 50003, 'Recharge is allowed only for prepaid subscribers.', 1;
        SELECT
            @PlanAmount = plan_amount,
            @PlanStatus = plan_status
        FROM plans
        WHERE plan_id = @PlanID;
        IF @PlanAmount IS NULL
            THROW 50004, 'Invalid recharge plan.', 1;
        IF @PlanStatus <> 'Active'
            THROW 50005, 'Selected plan is not active.', 1;
        IF @Amount < @PlanAmount
            THROW 50006, 'Recharge amount is below the plan amount.', 1;
        SET @NewBalance = @CurrentBalance + @Amount;
        UPDATE subscribers
        SET balance = @NewBalance,
            plan_id = @PlanID
        WHERE subscriber_id = @SubscriberID;
        INSERT INTO recharge_history
        (
            subscriber_id,
            plan_id,
            recharge_amount,
            recharge_date,
            balance_after_recharge
        )
        VALUES
        (
            @SubscriberID,
            @PlanID,
            @Amount,
            GETDATE(),
            @NewBalance
        );
        COMMIT;
        SELECT @NewBalance AS new_balance;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK;
        SET @NewBalance = NULL;
        THROW;
    END CATCH;
END;
GO
DECLARE @Balance DECIMAL(12,2);
EXEC dbo.usp_Recharge
    @SubscriberID = 101,
    @PlanID = 1,
    @Amount = 100,
    @NewBalance = @Balance OUTPUT;
SELECT @Balance AS UpdatedBalance;
GO
CREATE OR ALTER FUNCTION dbo.fn_ValidityDaysLeft
(
    @SubscriberID INT
)
RETURNS INT
AS
BEGIN
    DECLARE @DaysLeft INT;
    SELECT @DaysLeft =
        DATEDIFF(
            DAY,
            CAST(GETDATE() AS DATE),
            CAST(validity_end_date AS DATE)
        )
    FROM subscribers
    WHERE subscriber_id = @SubscriberID;
    RETURN @DaysLeft;
END;
GO
SELECT
    subscriber_id,
    subscriber_name,
    dbo.fn_ValidityDaysLeft(subscriber_id) AS validity_days_left
FROM subscribers;
GO
CREATE OR ALTER FUNCTION dbo.fn_LastFiveRecharges
(
    @SubscriberID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (5)
        recharge_id,
        subscriber_id,
        plan_id,
        recharge_amount,
        recharge_date,
        balance_after_recharge
    FROM recharge_history
    WHERE subscriber_id = @SubscriberID
    ORDER BY recharge_date DESC, recharge_id DESC
);
GO
SELECT *
FROM dbo.fn_LastFiveRecharges(101);
GO