SELECT
    b.flight_id,
    p.passenger_id,
    p.passenger_name,
    b.fare,
    RANK() OVER (
        PARTITION BY b.flight_id
        ORDER BY b.fare DESC
    ) AS fare_rank,
    DENSE_RANK() OVER (
        PARTITION BY b.flight_id
        ORDER BY b.fare DESC
    ) AS dense_fare_rank
FROM bookings b
INNER JOIN passengers p
    ON b.passenger_id = p.passenger_id
WHERE b.booking_status = 'Confirmed'
ORDER BY b.flight_id, b.fare DESC;
WITH FlightRevenue AS (
    SELECT
        b.booking_id,
        b.flight_id,
        p.passenger_id,
        p.passenger_name,
        b.fare,
        b.booking_date
    FROM bookings b
    INNER JOIN passengers p
        ON b.passenger_id = p.passenger_id
    WHERE b.booking_status = 'Confirmed'
),
RankedRevenue AS (
    SELECT
        booking_id,
        flight_id,
        passenger_id,
        passenger_name,
        fare,
        booking_date,
        RANK() OVER (
            PARTITION BY flight_id
            ORDER BY fare DESC
        ) AS fare_rank,
        DENSE_RANK() OVER (
            PARTITION BY flight_id
            ORDER BY fare DESC
        ) AS dense_fare_rank,
        SUM(fare) OVER (
            PARTITION BY flight_id
            ORDER BY booking_date, booking_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS running_revenue
    FROM FlightRevenue
)
SELECT
    booking_id,
    flight_id,
    passenger_id,
    passenger_name,
    fare,
    fare_rank,
    dense_fare_rank,
    running_revenue
FROM RankedRevenue
ORDER BY flight_id, booking_date, booking_id;