CREATE TABLE notification_log
(
    notification_id INT IDENTITY(1,1) PRIMARY KEY,
    subscriber_id INT NOT NULL,
    notification_message VARCHAR(200),
    notification_date DATETIME,
    is_read BIT DEFAULT 0
);
GO
CREATE OR ALTER PROCEDURE dbo.usp_LowBalanceNotificationsCursor
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @SubscriberID INT;
    DECLARE @Balance DECIMAL(12,2);
    DECLARE SubscriberCursor CURSOR LOCAL FAST_FORWARD
    FOR
        SELECT subscriber_id, balance
        FROM subscribers
        WHERE subscriber_type = 'Prepaid'
          AND balance < 50;
    BEGIN TRY
        OPEN SubscriberCursor;
        FETCH NEXT FROM SubscriberCursor
        INTO @SubscriberID, @Balance;
        WHILE @@FETCH_STATUS = 0
        BEGIN
            INSERT INTO notification_log
            (
                subscriber_id,
                notification_message,
                notification_date,
                is_read
            )
            VALUES
            (
                @SubscriberID,
                CONCAT(
                    'Low balance alert. Current balance: ',
                    @Balance
                ),
                GETDATE(),
                0
            );
            FETCH NEXT FROM SubscriberCursor
            INTO @SubscriberID, @Balance;
        END;
        CLOSE SubscriberCursor;
        DEALLOCATE SubscriberCursor;
        PRINT 'Notifications inserted using cursor.';
    END TRY
    BEGIN CATCH
        IF CURSOR_STATUS('local', 'SubscriberCursor') >= 0
            CLOSE SubscriberCursor;
        IF CURSOR_STATUS('local', 'SubscriberCursor') > -3
            DEALLOCATE SubscriberCursor;
        THROW;
    END CATCH;
END;
GO
EXEC dbo.usp_LowBalanceNotificationsCursor;
GO
INSERT INTO notification_log
(
    subscriber_id,
    notification_message,
    notification_date,
    is_read
)
SELECT
    subscriber_id,
    CONCAT(
        'Low balance alert. Current balance: ',
        balance
    ),
    GETDATE(),
    0
FROM subscribers
WHERE subscriber_type = 'Prepaid'
  AND balance <= 50;
GO
SELECT
    notification_id,
    subscriber_id,
    notification_message,
    notification_date,
    is_read
FROM notification_log
ORDER BY notification_date DESC;
GO