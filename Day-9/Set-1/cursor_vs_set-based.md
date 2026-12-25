# Cursor vs Set-Based Operations
## 1. Cursor-Based Approach
- A cursor processes records one at a time.
- It fetches one pending order during each iteration.
- It checks whether a follow-up record already exists.
- If no follow-up exists, it inserts a new record.
- It is useful when each record requires different processing logic.


## 2. Set-Based Approach
- Set-based operations process multiple records in a single SQL statement.
- INSERT INTO SELECT inserts follow-up records for all eligible orders.
- NOT EXISTS prevents duplicate follow-up records.
- It generally provides better performance for large datasets.


## 3. Comparison
| Cursor-Based | Set-Based |
|---|---|
| Processes one row at a time. | Processes multiple rows together. |
| Uses FETCH and WHILE. | Uses INSERT INTO SELECT. |
| More procedural code. | Simpler SQL statement. |
| Usually slower for large datasets. | Usually faster for large datasets. |
| Useful for row-by-row processing. | Suitable for bulk operations. |
| Requires cursor management. | Does not require cursor management. |


## 4. Expected Results
Both approaches identify orders that satisfy these conditions:
- Order status is Pending.
- Order date is older than three days.
- A follow-up record does not already exist.
The resulting follow-up table contains:
- Follow-up ID
- Order ID
- Follow-up date
- Follow-up note
- Follow-up status
=>Both approaches should produce the same logical records when executed against the same database state.


## 5. SQL Server Views vs MongoDB Views
| SQL Server View | MongoDB View |
|---|---|
| Created using CREATE VIEW. | Created using db.createView(). |
| Based on a SELECT query. | Based on an aggregation pipeline. |
| Can join multiple relational tables. | Can combine and aggregate collection data using pipeline stages. |
| Some simple views are updatable. | MongoDB views are read-only. |
| Supports WITH CHECK OPTION. | Does not support WITH CHECK OPTION. |


## 6. Stored Procedures and Functions
### Stored Procedure
- Performs business operations.
- Accepts input and output parameters.
- Can execute transactions and modify database records.
- Used for placing orders and updating stock.
### Scalar Function
- Returns one value.
- Used to calculate an order total including tax.
### Inline Table-Valued Function
- Returns a table.
- Used to display all orders belonging to a customer.


## 7. Conclusion
Views, stored procedures and functions help implement reusable business rules at the database level. Cursors support row-by-row processing, while set-based operations are generally more efficient for bulk processing. MongoDB views provide a read-only way to expose aggregated information.