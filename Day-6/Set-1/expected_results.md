# Set 1 – Retail Sales Reporting


| Table | Assumed columns |
|---|---|
| customers | customer_id, customer_name, city, created_at |
| products | product_id, product_name, category |
| orders | order_id, customer_id, order_date, order_total |
| order_items | order_item_id, order_id, product_id, quantity, unit_price |
| payments | payment_id, order_id, payment_date, amount, payment_status |


### Query 1 – Top 5 products by revenue
 **Columns:**`product_id`, `product_name`, `total_revenue`.

=>Returns up to five products, ordered from highest to lowest total revenue. Revenue is the sum of quantity multiplied by unit price for all order items belonging to each product.

### Query 2 – Month-wise sales
**Columns:**`sales_year`, `sales_month`, `sales_month_label`, `monthly_sales`.

=>Returns one row per year and month containing sales revenue for that period, in chronological order. The label uses the `yyyy-MM` format.

### Query 3 – Customers with more than three orders
**Columns:**`customer_id`, `customer_name`, `order_count`.

=>Returns only customers whose order count is greater than three. `HAVING` filters the grouped customer results.

### Query 4 – Average basket value per city
**Columns:**`city`, `average_basket_value`.

=>First calculates the total item value for each order, then averages those order values for each city. Cities are ordered by highest average basket value.

### Query 5 – Orders without payment
**Columns:**`order_id`, `customer_id`, `order_date`, `order_total`.

=>Returns orders with no matching row in `payments`. The `LEFT JOIN` retains every order, and `WHERE pay.payment_id IS NULL` selects unmatched orders.

### Query 6 – Customers with no orders
**Columns:**`customer_id`, `customer_name`, `city`.

=>Returns customers for whom no matching order exists. Customers are sorted by name.

### Query 7 – Product-category revenue share
**Columns:**`category`, `category_revenue`, `revenue_share_percent`.

=>Returns each category's total revenue and its percentage of overall product revenue. Revenue share is calculated as category revenue divided by total revenue, multiplied by 100.

### Query 8 – Day with the highest sales
**Columns:**`sales_day`, `daily_revenue`.

=>Returns the date or dates with the maximum daily revenue. `TOP (1) WITH TIES` includes multiple dates if they share the highest sales value.

### Query 9 – Customer-friendly output using SQL functions
`customer_id`, `customer_name_upper`, `customer_city_label`, `customer_since`, `customer_age_days`, `lifetime_order_value`.

- `UPPER` converts the customer name to uppercase.
- `CONCAT` combines the customer name and city.
- `FORMAT` displays the registration date in `dd-MMM-yyyy` format.
- `DATEDIFF` calculates the number of days since registration.
- `ROUND` formats lifetime order value to two decimal places.
- `COALESCE` displays zero when the sum of order totals is `NULL`.

### Query 10 – NULL behaviour in COUNT(*) , COUNT(column) and AVG
`all_order_rows`, `orders_with_non_null_total`, `average_non_null_order_total`.

Example: suppose `orders.order_total` contains `100`, `200`, and `NULL`.

| Expression | Result | Explanation |
|---|---:|---|
| `COUNT(*)` | 3 | Counts every row, including rows containing NULL. |
| `COUNT(order_total)` | 2 | Counts only non-NULL values in the specified column. |
| `AVG(order_total)` | 150 | Ignores NULL values and averages 100 and 200. |

=>`AVG` returns `NULL` if there are no non-NULL values to average.

## MongoDB aggregation results

### Pipeline 1 – Month-wise sales
**Fields:**`year`, `month`, `monthlySales`.

=>Unwinds the embedded order items, groups item revenue by year and month, rounds the result to two decimal places, and sorts chronologically.

### Pipeline 2 – Top products by revenue
**Fields:** `productId`, `productName`, `totalRevenue`.

=>Unwinds order items, groups them by product, calculates total product revenue, sorts descending, and returns the top five products.

### Pipeline 3 – Average basket value by city
**Fields:** `city`, `averageBasketValue`, `orderCount`.

=>Matches orders with numeric totals and a city value, groups orders by city, calculates the average order total and order count, and sorts cities by average basket value in descending order.

## Files 
- `reports.sql` – SQL Server reporting queries and NULL demonstration.
- `reports.js` – Three MongoDB aggregation pipelines.
- `expected_results.md` – Expected columns, result meanings, and NULL example.