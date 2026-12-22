# Set 1 – Logistics Shipment Analysis

## Schema
The SQL queries use the following tables:
- hubs(hub_id, hub_name, city)
- carriers(carrier_id, carrier_name)
- customers(customer_id, customer_name)
- employees(employee_id, employee_name, supervisor_id, hub_id)
- shipments(shipment_id, customer_id, carrier_id, origin_hub_id, destination_hub_id, shipment_date, expected_delivery_date, actual_delivery_date, shipping_cost, status)
- delivery_events(event_id, shipment_id, event_time, event_status, event_notes)
MongoDB collections:
- shipments
- delivery_events
- customers
- carriers
=>MongoDB collections use shipmentId, customerId and carrierId as matching fields. Date fields should be stored as BSON Date values.


## SQL Queries and Outputs

### 1. Delayed Shipments
**Join type:** INNER JOIN
**Purpose:** Find shipments delivered more than two days after the expected delivery date.
**Output:**
- Shipment ID
- Carrier name
- Expected delivery date
- Actual delivery date
- Delay in days
=>INNER JOIN returns shipments with matching carrier records.

### 2. Hubs Without Outbound Shipments
**Join type:** LEFT JOIN
**Purpose:** Find hubs that have not sent any shipments.
**Output:**
- Hub ID
- Hub name
=>LEFT JOIN retains all hubs. The NULL shipment ID identifies hubs without outbound shipments.

### 3. Employees and Supervisors
**Join type:** SELF JOIN with LEFT JOIN
**Purpose:** Display employees along with their supervisors.
**Output:**
- Employee ID
- Employee name
- Supervisor ID
- Supervisor name
=>The employees table is joined with itself because both employees and supervisors are stored in the same table.

### 4. Shipment Details
**Join type:** Multiple INNER JOIN
**Purpose:** Display shipment details with customer, carrier, origin hub and destination hub.
**Output:**
- Shipment ID
- Customer name
- Carrier name
- Origin hub
- Destination hub
- Shipment status
=>INNER JOIN returns records having matching related details.

### 5. Hubs and Outbound Shipments
**Join type:** LEFT JOIN
**Purpose:** Display all hubs and their outbound shipments.
**Output:**
- Hub ID
- Hub name
- Shipment ID
- Shipment status
=>All hubs are displayed even if they have no shipments.

### 6. Shipments and Delivery Events
**Join type:** FULL OUTER JOIN
**Purpose:** Display all shipments and delivery events, including unmatched records.
**Output:**
- Shipment ID
- Shipment status
- Event ID
- Event status
- Event time
=>FULL OUTER JOIN retains matching and unmatched records from both tables.

### 7. Customers Who Shipped to a Known Hub
**Subquery operator:** IN
**Purpose:** Find customers who have shipped to a hub present in the hubs table.
**Output:**
- Customer ID
- Customer name
=>IN checks whether the destination hub exists in the list returned by the subquery.

### 8. Customers Who Shipped to Every Hub
**Subquery operator:** NOT EXISTS
**Purpose:** Identify customers who have shipped to every hub.
**Output:**
- Customer ID
- Customer name
=>Nested NOT EXISTS checks whether there is any hub for which the customer has no shipment.

### 9. Carriers Above Overall Average Delay
**Subquery operator:** ALL
**Purpose:** Find carriers whose average delay is greater than the overall average delay.
**Output:**
- Carrier ID
- Carrier name
- Average delay
=>ALL compares the carrier average against every value returned by the subquery.

### 10. Carriers Above at Least One Hub Average
**Subquery operator:** ANY
**Purpose:** Find carriers whose average delay is greater than at least one hub's average delay.
**Output:**
- Carrier ID
- Carrier name
- Average delay
=>ANY returns true when the comparison succeeds for at least one subquery result.

### 11. Second-Highest Shipping Cost Per Hub
**Subquery type:** Nested subquery
**Purpose:** Find the second-highest distinct shipping cost for each origin hub.
**Output:**
- Hub ID
- Hub name
- Second-highest shipping cost
=>Hubs with fewer than two distinct shipping costs return NULL.


## Rewriting Subqueries as Joins

### Example 1: Customers with shipments
->An IN subquery can identify customers whose IDs exist in the shipments table.
->An INNER JOIN can return the same customer information by directly matching customer IDs.
""The JOIN form makes the table relationship clear and is convenient when additional shipment details are required. DISTINCT prevents duplicate customer rows.""

### Example 2: Shipments with delivery events
->An EXISTS subquery checks whether a shipment has at least one delivery event.
->An INNER JOIN can retrieve shipments and matching delivery events together.
""EXISTS is more readable when only checking whether a matching record exists. JOIN is more useful when event columns are required. DISTINCT may be needed to avoid duplicate shipment rows.""

## Join Type Explanation
- INNER JOIN: Returns only matching records from both tables.
- LEFT JOIN: Returns every record from the left table and matching records from the right table.
- FULL OUTER JOIN: Returns matching and unmatched records from both tables.
- SELF JOIN: Joins a table with itself to compare related rows.


## MongoDB Aggregation Pipelines

### 1. Shipments with Delivery Events
Uses $lookup to connect shipments with delivery events through shipmentId.
Expected output:
- Shipment ID
- Customer ID
- Carrier ID
- Shipment status
- Event status
- Event time
- Event notes

### 2. Customers with Their Shipments
Uses $lookup to connect customers with their shipments through customerId.
Expected output:
- Customer ID
- Customer name
- Shipment count
- Shipment details
=>Customers without shipments remain in the output with an empty shipments array.

### 3. Carriers with Delay Statistics
=>Uses pipeline-based $lookup to find shipments belonging to each carrier.
=>Calculates the delivery delay using $dateDiff.
Expected output:
- Carrier ID
- Carrier name
- Shipment count
- Average delay in days


## Embedding vs $lookup

**Embedding:**
- Stores related information inside the same document.
- Suitable when related information is small and frequently accessed together.
- Reduces the need for lookup operations.
- Useful when related data is usually updated together.

**$lookup:**
- Combines documents from different collections.
- Suitable when related data is large or independently maintained.
- Avoids unnecessary duplication of information.
- Useful when relationships must be queried dynamically.


## Conclusion
INNER JOIN, LEFT JOIN, FULL OUTER JOIN and SELF JOIN help retrieve related shipment information in different situations. Subqueries using IN, EXISTS, ANY and ALL support advanced filtering. MongoDB $lookup connects related documents across collections for shipment, customer and carrier analysis.