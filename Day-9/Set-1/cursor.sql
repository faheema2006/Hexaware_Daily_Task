CREATE OR ALTER PROCEDURE usp_CreatePendingOrderFollowups
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @OrderID INT;
    DECLARE OrderCursor CURSOR LOCAL FAST_FORWARD
    FOR
        SELECT order_id
        FROM orders
        WHERE order_status = 'Pending'
          AND order_date < DATEADD(DAY, -3, GETDATE());
    BEGIN TRY
        OPEN OrderCursor;
        FETCH NEXT FROM OrderCursor INTO @OrderID;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            IF NOT EXISTS (
                SELECT 1
                FROM order_followups
                WHERE order_id = @OrderID
            )
            BEGIN
                INSERT INTO order_followups
                (
                    order_id,
                    followup_date,
                    followup_note,
                    followup_status
                )
                VALUES
                (
                    @OrderID,
                    GETDATE(),
                    'Order pending for more than three days.',
                    'Open'
                );
            END;
            FETCH NEXT FROM OrderCursor INTO @OrderID;
        END;
        CLOSE OrderCursor;
        DEALLOCATE OrderCursor;
        PRINT 'Cursor follow-ups created successfully.';
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'OrderCursor') >= 0
            CLOSE OrderCursor;
        IF CURSOR_STATUS('local', 'OrderCursor') > -3
            DEALLOCATE OrderCursor;
        THROW;
    END CATCH;
END;
GO
EXEC usp_CreatePendingOrderFollowups;
GO
INSERT INTO order_followups
(
    order_id,
    followup_date,
    followup_note,
    followup_status
)
SELECT
    o.order_id,
    GETDATE(),
    'Order pending for more than three days.',
    'Open'
FROM orders o
WHERE o.order_status = 'Pending'
  AND o.order_date < DATEADD(DAY, -3, GETDATE())
  AND NOT EXISTS (
      SELECT 1
      FROM order_followups f
      WHERE f.order_id = o.order_id
  );
GO
SELECT
    f.followup_id,
    o.order_number,
    o.order_date,
    f.followup_date,
    f.followup_note,
    f.followup_status
FROM order_followups f
INNER JOIN orders o
    ON f.order_id = o.order_id
ORDER BY f.followup_date DESC;
GO