# Cursor vs Set-Based Performance Comparison
## 1. Cursor-Based Approach
- Uses a cursor to retrieve prepaid subscribers individually.
- Checks each subscriber's balance.
- Inserts a notification when the balance is below 50.
- Processes records one at a time.
- Requires more processing and cursor management.


## 2. Set-Based Approach
- Uses a single INSERT INTO SELECT statement.
- Selects all prepaid subscribers whose balance is below 50.
- Inserts notification records together.
- Requires fewer SQL statements.
- Usually performs better for large datasets.


## 3. Performance Comparison
| Cursor-Based | Set-Based |
|---|---|
| Processes one subscriber at a time. | Processes multiple subscribers together. |
| Uses FETCH and WHILE. | Uses INSERT INTO SELECT. |
| More procedural code. | Simpler SQL statement. |
| Usually slower for large datasets. | Usually faster for large datasets. |
| Requires cursor management. | Does not require cursor management. |
| Suitable for row-by-row processing. | Suitable for bulk processing. |


## 4. Measuring Execution Time
Execution time can be measured using:
- SYSUTCDATETIME() to capture start and end timestamps.
- DATEDIFF_BIG() to calculate elapsed time in microseconds.
- The same subscriber dataset and balance threshold must be used for both methods.
=>The cursor and set-based approaches should be tested separately under similar database conditions.


## 5. Expected Result
Both approaches should insert notifications for prepaid subscribers whose balance is below 50 currency units.
The notification contains:
- Subscriber ID
- Low-balance message
- Notification date
- Read status
=>The set-based approach is generally expected to complete faster because it avoids processing each subscriber individually.


## 6. Conclusion
Cursors are useful when individual records require separate processing. However, set-based SQL operations are generally more efficient for bulk data operations. MongoDB views provide a simple way to display unread notification counts grouped by subscriber.