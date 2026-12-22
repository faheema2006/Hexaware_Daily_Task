
# Set 2 – Insurance Policy Reporting

## Schema Assumptions

The SQL queries use the following assumed tables:

- customers: customer_id, customer_name, date_of_birth
- products: product_id, product_name
- agents: agent_id, agent_name
- policies: policy_id, policy_number, customer_id, product_id, agent_id, start_date, expiry_date, annual_premium, policy_status
- premiums: premium_id, policy_id, amount_paid, payment_date, payment_status
- claims: claim_id, policy_id, claim_amount, claim_status, claim_date, settlement_date, damage_category

Assumptions:
- Active policy status is 'Active'.
- Collected payment status is 'Collected'.
- Claim ratio = Total claim amount / Total collected premium × 100.
- MongoDB collection name is claims_notes.
- MongoDB date fields are stored as BSON Date values.

Actual results depend on the records in the database.

## SQL Expected Results

### 1. Policies Expiring in the Next 30 Days

Columns:
- policy_id
- masked_policy_number
- customer_name
- product_name
- expiry_date
- days_until_expiry

Displays policies expiring from today through the next 30 days, sorted by expiry date.

### 2. Premium Collected Per Product

Columns:
- product_id
- product_name
- premium_collected

Displays the total collected premium for each product in descending order.

### 3. Customers With More Than One Active Policy

Columns:
- customer_id
- customer_name
- active_policy_count

Displays customers who have more than one active policy.

### 4. Claim Ratio Per Product

Columns:
- product_id
- product_name
- total_claim_amount
- total_premium
- claim_ratio_percent

Displays total claims, collected premium and claim ratio percentage for each product.

### 5. Policies Without Claims

Columns:
- policy_id
- masked_policy_number
- customer_name
- product_name
- policy_status

Displays policies that do not have any matching claim record.

### 6. Average Premium By Age Band

Columns:
- age_band
- average_premium
- policy_count

Groups customers into:
- Under 25
- 25-34
- 35-44
- 45-54
- 55 and above

Displays the average annual premium and number of policies in each age group.

### 7. Monthly New Policies

Columns:
- policy_year
- policy_month
- policy_month_label
- new_policy_count

Displays the number of policies started in each month, arranged chronologically.

### 8. Top Five Agents By Premium

Columns:
- agent_id
- agent_name
- premium_collected

Displays the five agents with the highest total collected premium.

## WHERE vs HAVING

WHERE filters individual rows before grouping.

HAVING filters grouped results after GROUP BY.

Example:

WHERE policy_status = 'Active'

This selects only active policies before counting.

HAVING COUNT(policy_id) > 1

This selects customers who have more than one active policy after grouping.

## MongoDB Expected Results

### 1. Claims Per Status

Fields:
- claimStatus
- claimCount

Groups claims by status and displays the number of claims in each status.

### 2. Average Settlement Time

Fields:
- averageSettlementDays
- settledClaimCount

Calculates the average number of days between claim date and settlement date for settled claims.

### 3. Top Three Damage Categories

Fields:
- damageCategory
- claimCount

Displays the three damage categories with the highest number of claims.
