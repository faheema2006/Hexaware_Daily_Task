# Insurance Policy Renewal – Comparison Note
## 1. Views
The SQL Server view `vw_policy_due` displays policies that are due for renewal within the next 30 days.
- Combines policy and customer information.
- Displays only active policies.
- Hides sensitive information such as phone numbers and premium amounts.
- Simplifies policy renewal reporting.


## 2. Stored Procedure
The stored procedure `usp_RenewPolicy` automates policy renewal.
It performs the following operations:
1. Checks whether the policy exists.
2. Validates that the policy is active.
3. Checks whether the policy has a pending claim.
4. Calculates the renewal premium.
5. Extends the policy expiry date by one year.
6. Updates the policy information.
7. Inserts an audit record.
8. Commits the transaction if all operations succeed.
=>If an error occurs, the transaction is rolled back.


## 3. Functions
### Scalar Function
`fn_PremiumWithNoClaimDiscount`
- Accepts a policy ID and premium amount.
- Checks the policy's claim history.
- Applies a 10% discount if there are no pending or approved claims.
- Returns one calculated premium value.
### Table-Valued Function
`fn_RenewalQuotesByAgent`
- Accepts an agent ID.
- Retrieves active policies assigned to that agent.
- Displays customer details and current premiums.
- Calculates renewal quotes for eligible policies.
- Returns multiple rows.


## 4. Cursor-Based vs Set-Based Operations
| Cursor-Based | Set-Based |
|---|---|
| Processes one policy at a time. | Processes multiple policies together. |
| Uses FETCH and WHILE. | Uses UPDATE with EXISTS. |
| Requires cursor management. | Does not require cursor management. |
| More procedural code. | Simpler and shorter SQL. |
| Generally slower for large datasets. | Generally faster for bulk updates. |
| Useful for individual record processing. | Suitable for large-scale status updates. |
=>Both approaches update eligible policies to `Lapsed` and record each successful status change.


## 5. SQL Server Views vs MongoDB Views
| SQL Server View | MongoDB View |
|---|---|
| Created using CREATE VIEW. | Created using db.createView(). |
| Uses SELECT statements. | Uses aggregation pipelines. |
| Works with relational tables. | Works with collections. |
| Supports relational joins. | Supports aggregation stages such as $match and $project. |
| Some simple views can be updated. | MongoDB views are read-only. |


## 6. MongoDB View
The MongoDB view `unresolved_complaints`:
- Uses the customer_communications collection.
- Filters records where communication type is Complaint.
- Displays only unresolved complaints.
- Excludes unnecessary fields.
- Sorts complaints by communication date.


## 7. Conclusion
SQL Server views, stored procedures and functions help automate insurance policy renewal and premium calculations. Transactions maintain consistency between policy updates and audit records. Cursor-based and set-based approaches demonstrate two ways to update lapsed policies. MongoDB views simplify access to unresolved customer complaints.