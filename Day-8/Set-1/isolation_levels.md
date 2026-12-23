# Transaction Isolation Levels

## 1. READ COMMITTED
READ COMMITTED prevents a transaction from reading uncommitted changes made by another transaction.
- It is the default isolation level in SQL Server.
- It prevents dirty reads.
- A value can change between two SELECT statements in the same transaction.
- It may use shared locks or row-versioning when READ_COMMITTED_SNAPSHOT is enabled.


## 2. SNAPSHOT Isolation
SNAPSHOT isolation allows a transaction to read a consistent version of data as it existed when the transaction started.
- It uses row versioning.
- It prevents dirty reads.
- It prevents non-repeatable reads within the transaction.
- Readers generally do not block writers in the same way as locking-based READ COMMITTED.


## 3. Comparison
| READ COMMITTED | SNAPSHOT |
|---|---|
| Prevents dirty reads. | Prevents dirty reads. |
| May allow non-repeatable reads. | Prevents non-repeatable reads. |
| Reads committed data at each statement. | Reads a transaction-level consistent version. |
| Uses locking by default. | Uses row versioning. |
| Generally requires less version storage. | Requires version storage in the version store. |


## 4. MongoDB Multi-Document Transaction
MongoDB supports multi-document transactions on replica sets and sharded clusters.
The transfer example performs these operations in one transaction:
1. Checks that the sender account is active and has sufficient balance.
2. Checks that the receiver account is active.
3. Debits the sender account.
4. Credits the receiver account.
5. Inserts the transfer record.
6. Commits all changes together.
=>If an operation fails, the transaction is aborted and the changes are rolled back.


## 5. Cost of MongoDB Transactions
- Transactions add processing overhead compared with single-document updates.
- They can increase latency because multiple operations must be coordinated.
- They may hold resources and increase contention when transactions remain open for a long time.
- They require additional storage and processing for transaction and recovery information.
- They can reduce throughput under heavy concurrent workloads.
=>Transactions are useful when multiple documents must be updated consistently, such as transferring money between two bank accounts.


## 6. Conclusion
SQL Server and MongoDB transactions help maintain data consistency and reliability. COMMIT saves successful changes, ROLLBACK reverses failed changes, and SAVEPOINT allows partial rollback. READ COMMITTED and SNAPSHOT provide different isolation guarantees for concurrent operations.