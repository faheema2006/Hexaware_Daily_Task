CREATE TABLE policy_status_log
(
    log_id INT IDENTITY(1,1) PRIMARY KEY,
    policy_id INT NOT NULL,
    old_status VARCHAR(30),
    new_status VARCHAR(30),
    change_date DATETIME,
    change_reason VARCHAR(200)
);
GO
CREATE OR ALTER PROCEDURE dbo.usp_LapsePoliciesCursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @PolicyID INT;
    DECLARE @OldStatus VARCHAR(30);
    DECLARE PolicyCursor CURSOR LOCAL FAST_FORWARD
    FOR
        SELECT DISTINCT p.policy_id
        FROM policies p
        INNER JOIN premium_payments pp
            ON p.policy_id = pp.policy_id
        WHERE p.policy_status = 'Active'
          AND pp.due_date < CAST(GETDATE() AS DATE)
          AND pp.payment_status IN ('Unpaid', 'Pending');
    BEGIN TRY
        BEGIN TRAN;
        OPEN PolicyCursor;
        FETCH NEXT FROM PolicyCursor INTO @PolicyID;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            SELECT @OldStatus = policy_status
            FROM policies
            WHERE policy_id = @PolicyID;
            UPDATE policies
            SET policy_status = 'Lapsed'
            WHERE policy_id = @PolicyID
              AND policy_status = 'Active';
            IF @@ROWCOUNT > 0
            BEGIN
                INSERT INTO policy_status_log
                (
                    policy_id,
                    old_status,
                    new_status,
                    change_date,
                    change_reason
                )
                VALUES
                (
                    @PolicyID,
                    @OldStatus,
                    'Lapsed',
                    GETDATE(),
                    'Premium payment overdue.'
                );
            END;
            FETCH NEXT FROM PolicyCursor INTO @PolicyID;
        END;
        CLOSE PolicyCursor;
        DEALLOCATE PolicyCursor;
        COMMIT;
        PRINT 'Lapsed policies updated using cursor.';
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'PolicyCursor') >= 0
            CLOSE PolicyCursor;
        IF CURSOR_STATUS('local', 'PolicyCursor') > -3
            DEALLOCATE PolicyCursor;
        IF XACT_STATE() <> 0
            ROLLBACK;
        THROW;
    END CATCH;
END;
GO
EXEC dbo.usp_LapsePoliciesCursor;
GO
BEGIN TRY
    BEGIN TRAN;
    UPDATE p
    SET policy_status = 'Lapsed'
    OUTPUT
        INSERTED.policy_id,
        DELETED.policy_status,
        INSERTED.policy_status,
        GETDATE(),
        'Premium payment overdue.'
    INTO policy_status_log
    (
        policy_id,
        old_status,
        new_status,
        change_date,
        change_reason
    )
    FROM policies p
    WHERE p.policy_status = 'Active'
      AND EXISTS
      (
          SELECT 1
          FROM premium_payments pp
          WHERE pp.policy_id = p.policy_id
            AND pp.due_date < CAST(GETDATE() AS DATE)
            AND pp.payment_status IN ('Unpaid', 'Pending')
      );
    COMMIT;
    PRINT 'Lapsed policies updated using set-based approach.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK;
    THROW;
END CATCH;
GO
SELECT
    p.policy_id,
    p.policy_number,
    p.policy_status,
    l.old_status,
    l.new_status,
    l.change_date,
    l.change_reason
FROM policies p
INNER JOIN policy_status_log l
    ON p.policy_id = l.policy_id
ORDER BY l.change_date DESC;
GO