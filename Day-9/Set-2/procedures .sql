CREATE OR ALTER FUNCTION dbo.fn_PremiumWithNoClaimDiscount
(
    @PolicyID INT,
    @Premium DECIMAL(12,2)
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @ClaimCount INT;
    DECLARE @FinalPremium DECIMAL(12,2);
    SELECT @ClaimCount = COUNT(*)
    FROM claims
    WHERE policy_id = @PolicyID
      AND claim_status IN ('Pending', 'Approved');
    IF @ClaimCount = 0
        SET @FinalPremium = @Premium * 0.90;
    ELSE
        SET @FinalPremium = @Premium;
    RETURN ROUND(@FinalPremium, 2);
END;
GO
CREATE OR ALTER FUNCTION dbo.fn_RenewalQuotesByAgent
(
    @AgentID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        p.policy_id,
        p.policy_number,
        c.customer_name,
        p.premium_amount AS current_premium,
        dbo.fn_PremiumWithNoClaimDiscount(
            p.policy_id,
            p.premium_amount
        ) AS renewal_premium,
        p.expiry_date
    FROM policies p
    INNER JOIN customers c
        ON p.customer_id = c.customer_id
    WHERE p.agent_id = @AgentID
      AND p.policy_status = 'Active'
      AND p.expiry_date <= DATEADD(
          DAY, 30, CAST(GETDATE() AS DATE)
      )
);
GO
SELECT *
FROM dbo.fn_RenewalQuotesByAgent(1);
GO
CREATE OR ALTER PROCEDURE dbo.usp_RenewPolicy
    @PolicyID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        DECLARE @OldExpiry DATE;
        DECLARE @NewExpiry DATE;
        DECLARE @OldPremium DECIMAL(12,2);
        DECLARE @NewPremium DECIMAL(12,2);
        DECLARE @PolicyStatus VARCHAR(30);
        SELECT
            @OldExpiry = expiry_date,
            @OldPremium = premium_amount,
            @PolicyStatus = policy_status
        FROM policies WITH (UPDLOCK, HOLDLOCK)
        WHERE policy_id = @PolicyID;
        IF @OldExpiry IS NULL
            THROW 50001, 'Policy does not exist.', 1;
        IF @PolicyStatus <> 'Active'
            THROW 50002, 'Only active policies can be renewed.', 1;
        IF EXISTS (
            SELECT 1
            FROM claims
            WHERE policy_id = @PolicyID
              AND claim_status = 'Pending'
        )
            THROW 50003, 'Policy has a pending claim.', 1;
        SET @NewPremium =
            dbo.fn_PremiumWithNoClaimDiscount(
                @PolicyID,
                @OldPremium
            );
        SET @NewExpiry = DATEADD(YEAR, 1, @OldExpiry);
        UPDATE policies
        SET expiry_date = @NewExpiry,
            premium_amount = @NewPremium
        WHERE policy_id = @PolicyID;
        INSERT INTO policy_audit
        (
            policy_id,
            old_expiry_date,
            new_expiry_date,
            old_premium,
            new_premium,
            action_date,
            action_type
        )
        VALUES
        (
            @PolicyID,
            @OldExpiry,
            @NewExpiry,
            @OldPremium,
            @NewPremium,
            GETDATE(),
            'Policy Renewal'
        );
        COMMIT;
        PRINT 'Policy renewed successfully.';
        SELECT
            @PolicyID AS policy_id,
            @NewExpiry AS renewed_expiry_date,
            @NewPremium AS renewed_premium;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK;
        THROW;
    END CATCH;
END;
GO
EXEC dbo.usp_RenewPolicy
    @PolicyID = 101;
GO
SELECT *
FROM policy_audit
ORDER BY action_date DESC;
GO