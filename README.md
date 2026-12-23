<img width="1919" height="1033" alt="2026-12-23_11-03-08" src="https://github.com/user-attachments/assets/b56f1bda-39f6-4ad0-aa51-b48dcdb0ba9c" />
<img width="1911" height="1017" alt="2026-12-23_11-02-31" src="https://github.com/user-attachments/assets/0df056d1-d5fe-46fb-8ca8-3918f0ee0f5d" />
<img width="1920" height="1020" alt="2026-11-24_12-16-49" src="https://github.com/user-attachments/assets/3a9d6fd3-5f4b-4fc9-8265-87034c8ba195" />
<img width="1920" height="1020" alt="2026-11-24_12-17-48" src="https://github.com/user-attachments/assets/8e01ab83-904f-4e80-9984-441812212ae8" />

# retailedge-sql-window-functions
Analytical MySQL queries on the RetailEdge relational database demonstrating SQL window functions (ROW_NUMBER(), RANK(), and LAG())

---

## Database Schema

The queries run against the `retailedge` schema, populated via `retailedge_seed.sql`:

| Table | Description | Key Columns |
| :--- | :--- | :--- |
| **`products`** | Product catalog across 5 categories (`Electronics`, `Home Office`, `Sports`, `Kitchen`, `Stationery`) | `product_id` (PK), `name`, `category`, `unit_price`, `stock_quantity` |
| **`customers`** | Customer directory segmented by region and loyalty tier (`Gold`, `Silver`, `Bronze`) | `customer_id` (PK), `name`, `region`, `membership_tier` |
| **`orders`** | Transactional order line items linking customers and products | `order_id` (PK), `customer_id` (FK), `product_id` (FK), `quantity`, `unit_price`, `discount`, `order_date` |

---

## Setup & Usage

1. Open **MySQL Workbench** (or your preferred MySQL client).
2. Execute `retailedge_seed.sql` to create the `retailedge` database, tables, and sample records.
3. Run the analytical queries below against `USE retailedge;`.

---

## Analytical Tasks & Queries

### 1. Order Rank Within Each Category (`ROW_NUMBER()`)
**Objective:** Assign a unique sequential rank to every order within each product category, sorted by gross order value (`quantity * unit_price`) from highest to lowest.

```sql
-- Order Rank Within Each Category Using ROW_NUMBER()
SELECT
	p.category,
	o.order_id, 
    o.customer_id, 
    (o.quantity * o.unit_price) AS total_order_value,
    ROW_NUMBER() OVER (
		PARTITION BY category 
        ORDER BY  (quantity * unit_price) DESC
        ) AS category_row_num
FROM
	products p
JOIN 
	orders o
    ON p.product_id = o.product_id
ORDER BY p.category, category_row_num;
    
```
### 2. Customer Spend Ranking Across using RANK()
**Objective:** Aggregate total spend (`SUM`(`quantity * unit_price`)) per customer across all orders and rank customers from highest to lowest spend..

```sql
-- Customer Spend Ranking Across using RANK()
SELECT
	customer_id, 
    SUM(quantity * unit_price) AS total_spend, 
    RANK() OVER(
		ORDER BY SUM(quantity * unit_price) DESC
        ) AS Spend_rank
FROM 
	Orders
GROUP BY 
	customer_id
ORDER BY 
	Spend_rank ASC;

```
### 3. Sequential Previous Order Value (LAG())
**Objective:** Compare each order's gross value against the immediately preceding order in Ascending order (`order_date ASC`).

```sql
- Extract Previous Row Values Using LAG
USE retailedge;
SELECT
	order_id, 
    order_date, 
    (quantity * unit_price) AS order_value,
	LAG(quantity * unit_price) OVER (
		ORDER BY order_date ASC) AS previous_order_value
FROM orders
ORDER BY order_date ASC;

```
### 4. Calculate Rate of Change Between Consecutive Values
**Objective:** Extend the LAG() analysis to calculate the percentage change in gross order value from the previous order to the current order, rounded to 2 decimal places.

```sql
-- Calculate Rate of Change Between Consecutive Values
SELECT
	order_id, 
    order_date, 
    (quantity * unit_price) AS order_value,
	LAG(quantity * unit_price) OVER (
		ORDER BY order_date ASC) AS previous_order_value,
	-- Percentage change from previous_order_value to order_value:
     ROUND( 
		(
		((quantity * unit_price) - LAG(quantity * unit_price) OVER (ORDER BY order_date ASC)) 
		/ LAG(quantity * unit_price) OVER (ORDER BY order_date ASC)) * 100, 2
        ) AS rate_of_change
FROM orders
ORDER BY order_date ASC;

```
## Acknowledgments & License

* **Dataset & Exercise Prompts:** Provided as part of the **ALX Africa Data Science Program** (`retailedge` practice schema). All rights to the original curriculum materials and seed data remain with ALX Africa.
* **Original SQL Queries:** The analytical queries and documentation authored in this repository are licensed under the [MIT License](LICENSE).








