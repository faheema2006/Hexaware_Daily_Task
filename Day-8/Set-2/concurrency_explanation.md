# Airline Seat Booking and Concurrency Control

## 1. Booking Transaction
The booking transaction performs three main operations:
1. Checks whether the selected seat is available.
2. Inserts the passenger booking record.
3. Updates the seat status to Booked.
All operations are executed inside one transaction.
- COMMIT saves all changes.
- ROLLBACK cancels all changes if an error occurs.
- TRY...CATCH handles transaction errors.
=>This ensures that a booking record cannot be successfully created without updating the seat status.


## 2. READ COMMITTED
- READ COMMITTED prevents dirty reads.
- It allows transactions to read committed data.
- The conditional UPDATE obtains an update lock on the seat.
- Another session attempting to update the same seat must wait.
- After the first transaction commits, the second session finds that the seat is unavailable.
Result: Only one customer successfully books the seat.


## 3. SERIALIZABLE
- SERIALIZABLE is the strictest SQL Server isolation level.
- It prevents other transactions from inserting or modifying rows in a way that would change the results of the current transaction's reads.
- Locks are held until the transaction completes.
- Another session must wait until the first transaction finishes.
- The second customer cannot book the already reserved seat.
Result: Only one booking is confirmed.


## 4. READ COMMITTED vs SERIALIZABLE
| READ COMMITTED | SERIALIZABLE |
|---|---|
| Prevents dirty reads. | Prevents dirty reads and phantom reads. |
| Locks are generally held until the statement finishes. | Relevant locks are held until transaction completion. |
| Allows non-repeatable reads. | Prevents non-repeatable reads. |
| Generally offers more concurrency. | Can reduce concurrency because of stronger locking. |
| Conditional UPDATE protects the seat reservation. | Serializable locking protects the availability check and reservation. |


## 5. RANK and DENSE_RANK
- RANK assigns the same rank to passengers with equal fares.
- It skips subsequent rank numbers after ties.
- DENSE_RANK assigns the same rank to equal fares without skipping numbers.
- PARTITION BY flight_id restarts ranking for every flight.


## 6. Running Revenue Total
- A CTE organizes the flight booking data.
- SUM(fare) OVER calculates cumulative revenue.
- PARTITION BY flight_id maintains separate totals for each flight.
- ORDER BY booking_date and booking_id establishes transaction order.


## 7. MongoDB Transaction
MongoDB uses a session to perform multiple operations atomically.
1. Starts a session.
2. Begins a transaction using withTransaction.
3. Checks seat availability.
4. Updates the seat document.
5. Inserts the booking document.
6. Commits the transaction if all operations succeed.
7. Aborts the transaction if an operation fails.
=>MongoDB multi-document transactions require a replica set or sharded cluster.


## 8. Conclusion
Transactions maintain consistency in airline booking systems. READ COMMITTED and SERIALIZABLE help prevent conflicting seat reservations. RANK and DENSE_RANK support passenger fare analysis, while MongoDB transactions provide atomic updates across multiple documents.