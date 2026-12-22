# Retail Returns and Refund Analysis

## 1. Join Choices

### INNER JOIN
- Returns only matching records from both tables.
- Used to connect returns with sales, products, customers and refunds.
- Suitable when related information must exist in both tables.

### LEFT JOIN
- Returns all records from the left table and matching records from the right table.
- Used to identify stores without returns.
- NULL values appear when no matching return is found.

### SELF JOIN
- A table is joined with itself using different aliases.
- Used to display employees and their managers.
- The employee table is represented as two separate roles: employee and manager.

### Multiple Table JOIN
- Combines related information from several tables.
- Used to display return details along with customer, product and store information.


## 2. IN and NOT IN

### IN
- Checks whether a value exists in a list returned by a subquery.
- Used to find customers who have made returns.

### NOT IN
- Checks whether a value does not exist in a subquery result.
- Used to identify products that have never been returned.

### NULL Pitfall in NOT IN
- If a NOT IN subquery returns NULL, the comparison can become UNKNOWN.
- This can cause the query to return no rows.
- NULL values should be excluded from the subquery when using NOT IN.

### NOT EXISTS Correction
- NOT EXISTS checks whether the correlated subquery returns any matching row.
- It does not have the same NULL comparison problem.
- It is a reliable alternative for finding records without matching records.


## 3. ANY and ALL

### ANY
- ANY compares a value with at least one value returned by a subquery.
- The query identifies stores whose refund value is greater than at least one other store in the same region.

### ALL
- ALL compares a value with every value returned by a subquery.
- The query identifies stores whose refund value is greater than every other store in the same region.


## 4. Nested Subqueries

### Nested Query 1: Products with Above-Average Refund Value
- The inner query calculates the total completed refund value for each product.
- The outer query calculates the average of those product refund totals.
- The main query displays products whose refund value is above that average.
Expected output:
- Product ID
- Product name

### Nested Query 2: Stores with Above-Average Regional Refund Value
- The inner query calculates refund totals for stores in the same region.
- The next query calculates the average refund value for that region.
- The outer query displays stores whose refund total is greater than the regional average.
Expected output:
- Store ID
- Store name
- Region
=>Actual returned rows and values depend on the records in the database. Execute the queries in SQL Server Management Studio to obtain the results.


## 5. MongoDB $lookup Pipelines

### Pipeline 1
- Combines return feedback with sale item and product details.
- Displays product name, category, return quantity and feedback.

### Pipeline 2
- Combines return feedback with sale, customer and store details.
- Displays customer name, store name and region.

### Pipeline 3
- Combines return feedback with refund records.
- Groups returns by return reason.
- Calculates total returns and completed refund value.


## 6. SQL Server JOINs vs MongoDB $lookup
| SQL Server | MongoDB |
|---|---|
| Uses JOIN to combine tables. | Uses $lookup to combine collections. |
| Uses primary and foreign keys. | Uses matching fields between documents. |
| INNER JOIN returns matching records. | $lookup creates an array of matching documents; $unwind can produce individual records. |
| LEFT JOIN preserves unmatched left-side records. | $lookup returns an empty array when no match exists. |
| Uses SQL queries. | Uses aggregation pipelines. |


## 7. Conclusion
SQL Server JOINs and subqueries help analyse returns, refunds, products, customers and stores using relational data. MongoDB $lookup pipelines provide similar combined reports across collections. Both approaches support retail reporting and business analysis.