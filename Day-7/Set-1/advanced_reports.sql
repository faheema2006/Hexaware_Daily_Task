SELECT
    s.shipment_id,
    c.carrier_name,
    s.expected_delivery_date,
    s.actual_delivery_date,
    DATEDIFF(DAY, s.expected_delivery_date, s.actual_delivery_date) AS delay_days
FROM shipments s
INNER JOIN carriers c ON s.carrier_id = c.carrier_id
WHERE s.actual_delivery_date > DATEADD(DAY, 2, s.expected_delivery_date)
ORDER BY delay_days DESC;
SELECT
    h.hub_id,
    h.hub_name
FROM hubs h
LEFT JOIN shipments s ON h.hub_id = s.origin_hub_id
WHERE s.shipment_id IS NULL;
SELECT
    e.employee_id,
    e.employee_name,
    sup.employee_id AS supervisor_id,
    sup.employee_name AS supervisor_name
FROM employees e
LEFT JOIN employees sup ON e.supervisor_id = sup.employee_id;
SELECT
    s.shipment_id,
    cu.customer_name,
    ca.carrier_name,
    oh.hub_name AS origin_hub,
    dh.hub_name AS destination_hub,
    s.status
FROM shipments s
INNER JOIN customers cu ON s.customer_id = cu.customer_id
INNER JOIN carriers ca ON s.carrier_id = ca.carrier_id
INNER JOIN hubs oh ON s.origin_hub_id = oh.hub_id
INNER JOIN hubs dh ON s.destination_hub_id = dh.hub_id;
SELECT
    h.hub_id,
    h.hub_name,
    s.shipment_id,
    s.status
FROM hubs h
LEFT JOIN shipments s ON h.hub_id = s.origin_hub_id
ORDER BY h.hub_id;
SELECT
    s.shipment_id,
    s.status AS shipment_status,
    de.event_id,
    de.event_status,
    de.event_time
FROM shipments s
FULL OUTER JOIN delivery_events de
ON s.shipment_id = de.shipment_id
ORDER BY s.shipment_id;
SELECT DISTINCT
    cu.customer_id,
    cu.customer_name
FROM customers cu
WHERE cu.customer_id IN (
    SELECT s.customer_id
    FROM shipments s
    WHERE s.destination_hub_id IN (
        SELECT hub_id FROM hubs
    )
);
SELECT
    cu.customer_id,
    cu.customer_name
FROM customers cu
WHERE NOT EXISTS (
    SELECT 1
    FROM hubs h
    WHERE NOT EXISTS (
        SELECT 1
        FROM shipments s
        WHERE s.customer_id = cu.customer_id
        AND s.destination_hub_id = h.hub_id
    )
);
WITH CarrierDelay AS (
    SELECT
        carrier_id,
        AVG(CAST(DATEDIFF(DAY, expected_delivery_date,
            actual_delivery_date) AS DECIMAL(10,2))) AS average_delay
    FROM shipments
    WHERE actual_delivery_date IS NOT NULL
    AND expected_delivery_date IS NOT NULL
    GROUP BY carrier_id
),
OverallDelay AS (
    SELECT AVG(CAST(DATEDIFF(DAY, expected_delivery_date,
        actual_delivery_date) AS DECIMAL(10,2))) AS average_delay
    FROM shipments
    WHERE actual_delivery_date IS NOT NULL
    AND expected_delivery_date IS NOT NULL
)
SELECT
    c.carrier_id,
    c.carrier_name,
    cd.average_delay
FROM CarrierDelay cd
INNER JOIN carriers c ON c.carrier_id = cd.carrier_id
WHERE cd.average_delay > ALL (
    SELECT average_delay
    FROM OverallDelay
);
WITH CarrierDelay AS (
    SELECT
        carrier_id,
        AVG(CAST(DATEDIFF(DAY, expected_delivery_date,
            actual_delivery_date) AS DECIMAL(10,2))) AS average_delay
    FROM shipments
    WHERE actual_delivery_date IS NOT NULL
    AND expected_delivery_date IS NOT NULL
    GROUP BY carrier_id
),
HubDelay AS (
    SELECT
        origin_hub_id,
        AVG(CAST(DATEDIFF(DAY, expected_delivery_date,
            actual_delivery_date) AS DECIMAL(10,2))) AS average_delay
    FROM shipments
    WHERE actual_delivery_date IS NOT NULL
    AND expected_delivery_date IS NOT NULL
    GROUP BY origin_hub_id
)
SELECT
    c.carrier_id,
    c.carrier_name,
    cd.average_delay
FROM CarrierDelay cd
INNER JOIN carriers c ON c.carrier_id = cd.carrier_id
WHERE cd.average_delay > ANY (
    SELECT average_delay
    FROM HubDelay
    WHERE average_delay IS NOT NULL
);
SELECT
    h.hub_id,
    h.hub_name,
    (
        SELECT MAX(s1.shipping_cost)
        FROM shipments s1
        WHERE s1.origin_hub_id = h.hub_id
        AND s1.shipping_cost < (
            SELECT MAX(s2.shipping_cost)
            FROM shipments s2
            WHERE s2.origin_hub_id = h.hub_id
        )
    ) AS second_highest_shipping_cost
FROM hubs h;
SELECT DISTINCT
    cu.customer_id,
    cu.customer_name
FROM customers cu
INNER JOIN shipments s ON cu.customer_id = s.customer_id;
SELECT DISTINCT
    s.shipment_id,
    s.status
FROM shipments s
INNER JOIN delivery_events de ON s.shipment_id = de.shipment_id;
SELECT
    c.carrier_id,
    c.carrier_name,
    AVG(CAST(DATEDIFF(DAY, s.expected_delivery_date,
        s.actual_delivery_date) AS DECIMAL(10,2))) AS average_delay
FROM carriers c
INNER JOIN shipments s ON c.carrier_id = s.carrier_id
WHERE s.actual_delivery_date IS NOT NULL
AND s.expected_delivery_date IS NOT NULL
GROUP BY c.carrier_id, c.carrier_name
HAVING AVG(CAST(DATEDIFF(DAY, s.expected_delivery_date,
    s.actual_delivery_date) AS DECIMAL(10,2))) >
(
    SELECT AVG(CAST(DATEDIFF(DAY, expected_delivery_date,
        actual_delivery_date) AS DECIMAL(10,2)))
    FROM shipments
    WHERE actual_delivery_date IS NOT NULL
    AND expected_delivery_date IS NOT NULL
);