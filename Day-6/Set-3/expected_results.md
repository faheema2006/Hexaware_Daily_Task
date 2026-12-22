
# Set 3 – Telecom Usage and Billing Reporting

## Schema Assumptions

The SQL queries use these assumed tables and columns:

- subscribers: subscriber_id, subscriber_name, circle_id, plan_id
- plans: plan_id, plan_name, data_limit_gb
- circles: circle_id, circle_name
- call_records: call_id, subscriber_id, call_date, duration_minutes, data_used_gb
- invoices: invoice_id, invoice_number, subscriber_id, invoice_date, due_date, total_amount, payment_status

MongoDB collection: usage_events

Assumed MongoDB fields:
- eventTime
- sessionDurationMinutes
- cellTower
- dataUsedMB

Date fields should be stored as BSON Date values.

## SQL Queries and Expected Outputs

### 1. Total Call Minutes Per Plan

**Purpose:** Calculate the total call duration for subscribers using each plan.

**Expected columns:**
- plan_id
- plan_name
- total_call_minutes

Results are sorted by total call minutes in descending order.

### 2. Subscribers Exceeding Their Data Limit

**Purpose:** Identify subscribers whose total data usage is greater than their plan's data limit.

**Expected columns:**
- subscriber_id
- subscriber_name
- plan_name
- data_limit_gb
- total_data_used_gb

Only subscribers exceeding their data limit are displayed.

### 3. Month-wise Revenue

**Purpose:** Calculate the revenue received each month from paid invoices.

**Expected columns:**
- invoice_year
- invoice_month
- invoice_month_label
- monthly_revenue

Results are grouped by year and month and arranged chronologically.

### 4. Invoices Overdue by More Than 15 Days

**Purpose:** Identify unpaid invoices whose due date is more than 15 days before the current date.

**Expected columns:**
- invoice_id
- formatted_invoice_number
- subscriber_id
- invoice_date
- due_date
- total_amount
- overdue_days
- due_date_status

Invoice numbers are formatted with the INV- prefix and six-digit padding.

### 5. Subscribers With No Usage

**Purpose:** Find subscribers who do not have any matching call records.

**Expected columns:**
- subscriber_id
- subscriber_name
- plan_name

A LEFT JOIN retains subscribers without matching usage records.

### 6. Average Revenue Per User (ARPU) by Circle

**Purpose:** Calculate average paid invoice revenue per subscriber in each circle.

**Expected columns:**
- circle_id
- circle_name
- arpu

ARPU is calculated as total paid invoice revenue divided by the number of distinct subscribers in that circle.

### 7. Plan Popularity

**Purpose:** Count the subscribers registered under each plan.

**Expected columns:**
- plan_id
- plan_name
- subscriber_count

Plans are sorted from most popular to least popular.

### 8. Top 10 Data Consumers

**Purpose:** Identify the ten subscribers with the highest total data usage.

**Expected columns:**
- subscriber_id
- subscriber_name
- total_data_used_gb

Results are sorted by data usage in descending order.

## NULL Behavior: SUM and AVG

The NULL demonstration uses a LEFT JOIN to retain subscribers even when they have no usage records.

- COUNT(*) counts all joined rows.
- COUNT(data_used_gb) counts only non-NULL usage values.
- SUM(data_used_gb) ignores NULL values.
- AVG(data_used_gb) ignores NULL values when calculating the average.

For subscribers with no usage rows, the LEFT JOIN produces a row with NULL usage values. Their SUM and AVG values are NULL.

NULL is not treated as zero by SUM or AVG. Use COALESCE when a report specifically requires missing values to display as zero.

## MongoDB Aggregation Pipelines

### 1. Hourly Usage

**Expected fields:**
- hour
- totalUsageMB
- eventCount

Groups usage events by hour and calculates total data usage and event count.

### 2. Average Session Length

**Expected fields:**
- averageSessionMinutes
- totalSessions

Calculates the average session duration and total number of valid sessions.

### 3. Busiest Cell Tower

**Expected fields:**
- cellTower
- totalEvents
- totalUsageMB

Groups events by cell tower and identifies the tower with the highest event count.

## Deliverables

- reports.sql – SQL reporting queries and NULL demonstration.
- reports.js – Three MongoDB aggregation pipelines.
- expected_results.md – Query purposes and expected output descriptions.
