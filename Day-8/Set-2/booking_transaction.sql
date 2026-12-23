DECLARE @FlightID INT = 101;
DECLARE @SeatID INT = 501;
DECLARE @PassengerID INT = 1001;
DECLARE @Fare DECIMAL(10,2) = 4500.00;
BEGIN TRY
    BEGIN TRAN;
    IF @Fare <= 0
        THROW 50001, 'Fare must be greater than zero.', 1;
    IF NOT EXISTS (
        SELECT 1
        FROM passengers
        WHERE passenger_id = @PassengerID
    )
        THROW 50002, 'Passenger does not exist.', 1;
    IF NOT EXISTS (
        SELECT 1
        FROM seats WITH (UPDLOCK, HOLDLOCK)
        WHERE seat_id = @SeatID
          AND flight_id = @FlightID
          AND seat_status = 'Available'
    )
        THROW 50003, 'Seat is unavailable or does not exist.', 1;
    INSERT INTO bookings
    (
        flight_id,
        seat_id,
        passenger_id,
        fare,
        booking_status,
        booking_date
    )
    VALUES
    (
        @FlightID,
        @SeatID,
        @PassengerID,
        @Fare,
        'Confirmed',
        GETDATE()
    );
    UPDATE seats
    SET seat_status = 'Booked'
    WHERE seat_id = @SeatID
      AND flight_id = @FlightID
      AND seat_status = 'Available';
    IF @@ROWCOUNT = 0
        THROW 50004, 'Seat booking failed.', 1;
    COMMIT;
    PRINT 'Seat booked successfully.';
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK;
    PRINT ERROR_MESSAGE();
    THROW;
END CATCH;
SELECT
    b.booking_id,
    b.flight_id,
    b.seat_id,
    p.passenger_name,
    b.fare,
    b.booking_status,
    s.seat_number,
    s.seat_status
FROM bookings b
INNER JOIN passengers p
    ON b.passenger_id = p.passenger_id
INNER JOIN seats s
    ON b.seat_id = s.seat_id
WHERE b.flight_id = 101
  AND b.seat_id = 501;