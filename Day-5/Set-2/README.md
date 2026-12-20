# Set 2 — Bank Branch Accounts and Customer Activity

## Files
- `schema.sql` — creates the normalized SQL Server database and tables.
- `seed_data.sql` — inserts sample relational records and demonstrates queries using AND, OR, IN and BETWEEN, plus sample UPDATE and DELETE statements.
- `identity_tests.sql` — safely demonstrates DELETE, TRUNCATE and DROP using a separate test table, including rollback behaviour.
- `collections.js` — creates a capped MongoDB collection, inserts 20 activity documents and queries the last five login events for CUST001.
- `normalization_and_keys.txt` — 1NF, 2NF, 3NF/BCNF explanation, candidate keys and composite-key discussion.
- `mongodb_justification.txt` — why activity logs are suitable for MongoDB.
- `er_diagram.mmd` — Mermaid ER diagram source.

## Suggested execution order
1. Open SQL Server Management Studio and run `schema.sql`.
2. Run `seed_data.sql`.
3. Run `identity_tests.sql` separately. It uses only `IdentityActionTest`, not the banking tables.
4. Open MongoDB Shell (`mongosh`) and run `collections.js` against a MongoDB server.

## Notes
- The SQL scripts target SQL Server.
- The MongoDB script uses `use("BankBranchDB")`, supported by mongosh.
- The example last completed calendar quarter in `seed_data.sql` is 1 July 2026 to 30 September 2026. Change the two dates if your instructor expects a different reporting quarter.
- The schema script drops and recreates only the assignment tables inside `BankBranchDB`; do not run it against a database containing data you need to preserve.
- Account numbers are globally unique in this design. Therefore, the final schema does not require a composite primary key.
