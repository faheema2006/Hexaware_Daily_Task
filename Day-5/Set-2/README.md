# Set 2 — Bank Branch Accounts and Customer Activity

## Files
- `schema.sql` — creates the normalized SQL Server database and tables.
- `seed_data.sql` — inserts sample relational records and demonstrates queries using AND, OR, IN and BETWEEN, plus sample UPDATE and DELETE statements.
- `identity_tests.sql` — safely demonstrates DELETE, TRUNCATE and DROP using a separate test table, including rollback behaviour.
- `collections.js` — creates a capped MongoDB collection, inserts 20 activity documents and queries the last five login events for CUST001.
- `normalization_and_keys.txt` — 1NF, 2NF, 3NF/BCNF explanation, candidate keys and composite-key discussion.
- `mongodb_justification.txt` — why activity logs are suitable for MongoDB.
- `er_diagram.mmd` — Mermaid ER diagram source.

