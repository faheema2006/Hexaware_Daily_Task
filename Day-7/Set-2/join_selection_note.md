# Set 2 – Banking Loan and Credit Analysis

## Schema 
The SQL queries use the following assumed tables:
- customers(customer_id, customer_name)
- branches(branch_id, branch_name)
- loans(loan_id, customer_id, branch_id, loan_amount, loan_date, loan_status)
- repayments(repayment_id, loan_id, repayment_date, amount_paid, instalment_number)
- guarantors(guarantor_id, loan_id, customer_id)
- loan_instalments(instalment_id, loan_id, due_date, payment_status)
MongoDB collections:
- loans
- customers
- repayments
=>The MongoDB collections use customerId and loanId as matching fields. Date fields are BSON Date values.
=>Actual output depends on the records available in the database.


## SQL Queries and Expected Outputs

### 1. Loans Overdue by More Than Three Instalments
**Join type:** INNER JOIN
**Purpose:** Identify loans with more than three unpaid instalments past their due dates.
**Columns:**
- loan_id
- customer_name
- branch_name
- overdue_instalments

### 2. Customers With Loans in More Than One Branch
**Join type:** INNER JOIN
**Purpose:** Identify customers who have loans in multiple branches.
**Columns:**
- customer_id
- customer_name
- branch_count

### 3. Guarantors Who Are Also Borrowers
**Join type:** SELF-relationship through customer and loan tables
**Purpose:** Find customers who act as guarantors and also have their own loans.
**Columns:**
- guarantor_customer_id
- customer_name
- borrower_loan_id

### 4. Branches With No Loans
**Join type:** LEFT JOIN
**Purpose:** Find branches that do not have any loan records.
**Columns:**
- branch_id
- branch_name

### 5. Total Loan Exposure Per Customer
**Join type:** INNER JOIN
**Purpose:** Calculate the total loan amount for each customer.
**Columns:**
- customer_id
- customer_name
- total_loan_exposure

### 6. Customers Whose Exposure Exceeds Their Branch Average
**Subquery type:** Correlated subquery
**Purpose:** Compare each customer's total loan exposure with the average customer exposure in the same branch.
**Columns:**
- customer_id
- customer_name
- branch_id
- total_loan_exposure
=>The inner query refers to the branch ID from the outer query.

### 7. Customers With Loans but No Repayment in the Last 60 Days
**Subquery type:** EXISTS and NOT EXISTS
**Purpose:** Find customers with loans that have no repayment recorded in the last 60 days.
**Columns:**
- customer_id
- customer_name
- loan_id
=>EXISTS verifies that the customer has a loan. NOT EXISTS checks that no recent repayment exists for that loan.

### 8. Branches With Highest Loan Above Bank-wide Average
**Subquery type:** Nested subquery
**Purpose:** Find branches whose maximum loan amount is greater than the average of all branch maximum loan amounts.
**Columns:**
- branch_id
- branch_name
- highest_loan

### 9. Loan Details
**Join type:** INNER JOIN
**Purpose:** Display loan details with customer and branch information.
**Columns:**
- loan_id
- customer_name
- branch_name
- loan_amount
- loan_status

### 10. Customers Without Loans
**Join type:** LEFT JOIN
**Purpose:** Find customers who have not taken any loans.
**Columns:**
- customer_id
- customer_name

### 11. Exposure Above Overall Customer Average
**Subquery type:** Uncorrelated subquery
**Purpose:** Compare each customer's total loan exposure against the overall average customer exposure.
**Columns:**
- customer_id
- customer_name
- total_exposure
=>The inner query calculates the average independently of the outer query.

### 12. Last Repayment for Each Loan
**Subquery type:** Correlated subquery
**Purpose:** Retrieve the latest repayment date and amount for every loan.
**Columns:**
- loan_id
- customer_name
- repayment_date
- amount_paid


## Join Selection Explanation

### INNER JOIN
=>Returns only matching records from both tables.
=>Used when loan records must have corresponding customers and branches.

### LEFT JOIN
=>Returns all records from the left table and matching records from the right table.
=>Used to identify branches without loans and customers without loans.

### SELF JOIN
=>A table is joined with itself to compare related records.
=>The guarantor and borrower relationship is identified by matching the guarantor's customer ID with the customer ID of a borrower.

### Subqueries
- Correlated subquery: Depends on a value from the outer query.
- Uncorrelated subquery: Runs independently of the outer query.
- EXISTS: Checks whether a matching record exists.
- NOT EXISTS: Checks whether a matching record does not exist.


## MongoDB Aggregation Pipelines

### 1. Loans With Customer and Repayment Details
Uses `$lookup` to combine loans with customers and repayments.
Expected fields:
- loanId
- loanAmount
- loanStatus
- customerName
- repayments

### 2. Customer Loan Summary
Uses `$lookup` to retrieve customer details for each loan.
Groups loans by customer and calculates:
- customerId
- customerName
- totalLoans
- totalLoanExposure

### 3. Last Repayment for Each Loan
=>Uses pipeline-based `$lookup` to find repayments for each loan.
=>Sorts repayment records by repayment date in descending order and limits the result to the latest repayment.
Expected fields:
- loanId
- customerId
- loanAmount
- lastRepaymentDate
- lastRepaymentAmount


## Conclusion
SQL joins and subqueries help the bank analyse customer loan exposure, branch performance, overdue instalments and repayment activity.MongoDB `$lookup` combines loan, customer and repayment documents to generate useful banking reports.