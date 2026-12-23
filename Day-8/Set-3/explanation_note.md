# Retail Inventory Reservation

## 1. Stock Reservation Transaction
A stock reservation transaction performs the following operations:
1. Checks whether the requested quantity is available.
2. Decrements the product stock.
3. Inserts the order record.
4. Inserts the order item details.
5. Commits the transaction if all operations succeed.
=>If stock is insufficient or an error occurs, ROLLBACK cancels the changes.
=>This prevents stock from being reduced without a corresponding order.


## 2. Rollback Demonstration
- The test requests more stock than is available.
- The conditional UPDATE does not modify any row.
- An error is raised using THROW.
- The CATCH block rolls back the transaction.
- The final SELECT compares stock before and after the operation.
Result:The stock quantity remains unchanged, and no order is created by the failed transaction.


## 3. Correlated Subquery
A correlated subquery depends on the current row of the outer query.
In this assignment:
- The outer query selects products.
- The inner query calculates the average stock for the current product's category.
- The product is displayed when its stock is below that category average.
=>This helps identify products that may need restocking.


## 4. CTE and ROW_NUMBER
A Common Table Expression (CTE) temporarily organizes product sales information.
- SUM calculates total sales revenue.
- ROW_NUMBER assigns a sequential rank to products.
- PARTITION BY category_id restarts the ranking for each category.
- The outer query selects only the first three products in each category.
=>The report identifies the top three products by sales revenue within every category.


## 5. LAG and LEAD
LAG and LEAD are SQL window functions.
- LAG retrieves the previous month's sales.
- LEAD retrieves the next month's sales.
- PARTITION BY product_id calculates the comparison separately for each product.
- ORDER BY sales_year and sales_month maintains chronological order.
=>These functions help analyse monthly sales growth and decline.


## 6. MongoDB Single-Document Atomic Update
MongoDB supports atomic updates at the individual document level.
The stock_update.js example uses:
- updateOne() to update a product document.
- $inc to decrease the stock quantity.
- $gte to ensure sufficient stock is available.
- modifiedCount to confirm whether the update succeeded.
=>A single-document update is suitable when only the product stock document needs to change.


## 7. When MongoDB Transactions Are Required
A multi-document transaction is required when stock reservation and order creation must succeed or fail together across separate documents.
For example:
1. Update the product stock document.
2. Insert the order document.
3. Insert one or more order item documents.
=>If any operation fails, the transaction is aborted so the stock and order records remain consistent.
=>If the application only updates one product document atomically, a multi-document transaction is unnecessary.


## 8. Comparison
| Single-document update | Multi-document transaction |
|---|---|
| Updates one document atomically. | Updates multiple documents atomically. |
| Uses operations such as $inc. | Uses a session and transaction. |
| Has lower overhead. | Has additional processing overhead. |
| Suitable for independent stock updates. | Suitable for stock and order creation together. |
| Does not automatically create related order records. | Can coordinate stock, orders and order items. |


## 9. Conclusion
Transactions help maintain inventory accuracy during order placement. Correlated subqueries identify low-stock products, CTEs rank products by sales, and LAG and LEAD compare monthly sales. MongoDB provides atomic single-document updates and multi-document transactions for operations involving multiple collections.