# SQL Concepts & Reference Guide (All 25 Queries + Expected Outputs)

This document maps all **25 Important SQL Queries**, explains the SQL concepts behind each one, and lists the exact expected outputs produced against the seeded `ecommerce_management` dataset (`03_insert_sample_data.sql`).

> **Revenue Convention Used Consistently**:
> - **Valid Orders** (`CONFIRMED`, `SHIPPED`, `DELIVERED`) exclude `CANCELLED` orders and unpaid `PENDING` orders (whose payments `FAILED`).
> - **Realized Revenue** counts transactions in `payments` where `payment_status = 'SUCCESS'`.

---

## Part A: All 25 Important SQL Queries & Expected Outputs

### Query 1: Display all available products (`05_basic_queries.sql`)
* **Concepts**: `SELECT`, `WHERE`, logical `AND`, `ORDER BY`.
```sql
SELECT product_id, product_name, price, stock_quantity, product_status
FROM products
WHERE product_status = 'AVAILABLE' AND stock_quantity > 0
ORDER BY product_id;
```
* **Expected Output**: Returns **24 rows** (all 26 products except ID `11` `Fabindia Cotton Kurta Set` which is `OUT_OF_STOCK` with stock `0`, and ID `26` `Belkin USB-C 7-in-1 Hub` which is `DISCONTINUED` with stock `0`).

---

### Query 2: Find products belonging to a particular category (`05_basic_queries.sql`)
* **Concepts**: `INNER JOIN`, `WHERE` filter on `category_name`, `ORDER BY DESC`.
```sql
SELECT p.product_id, p.product_name, c.category_name, p.price, p.stock_quantity, p.product_status
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
WHERE c.category_name = 'Electronics'
ORDER BY p.price DESC;
```
* **Expected Output (6 rows)**:

| product_id | product_name | category_name | price | stock_quantity | product_status |
|---:|---|---|---:|---:|---|
| 1 | Lenovo IdeaPad Slim 5 Laptop | Electronics | 58999.00 | 12 | AVAILABLE |
| 4 | Apple iPad 10th Gen Tablet | Electronics | 34900.00 | 9 | AVAILABLE |
| 6 | LG 43-inch 4K Smart TV | Electronics | 32990.00 | 4 | AVAILABLE |
| 2 | Samsung Galaxy A55 Smartphone | Electronics | 24999.00 | 18 | AVAILABLE |
| 3 | Sony WH-1000XM5 Headphones | Electronics | 22999.00 | 3 | AVAILABLE |
| 5 | Logitech MX Master 3S Mouse | Electronics | 8995.00 | 25 | AVAILABLE |

---

### Query 3: Display products priced above ₹10,000 (`05_basic_queries.sql`)
* **Concepts**: Comparison operator (`>`), `ORDER BY DESC`.
```sql
SELECT product_id, product_name, price, stock_quantity
FROM products
WHERE price > 10000.00
ORDER BY price DESC;
```
* **Expected Output (9 rows)**: IDs `1` (58,999), `4` (34,900), `6` (32,990), `19` (29,900), `22` (28,999), `2` (24,999), `3` (22,999), `17` (14,500), `16` (11,999).

---

### Query 4: Find the 5 most expensive products (`05_basic_queries.sql`)
* **Concepts**: `ORDER BY DESC`, `LIMIT`.
```sql
SELECT product_id, product_name, price, stock_quantity
FROM products
ORDER BY price DESC
LIMIT 5;
```
* **Expected Output (5 rows)**:

| product_id | product_name | price | stock_quantity |
|---:|---|---:|---:|
| 1 | Lenovo IdeaPad Slim 5 Laptop | 58999.00 | 12 |
| 4 | Apple iPad 10th Gen Tablet | 34900.00 | 9 |
| 6 | LG 43-inch 4K Smart TV | 32990.00 | 4 |
| 19 | Dyson V8 Cordless Vacuum | 29900.00 | 4 |
| 22 | PowerMax Motorized Treadmill | 28999.00 | 2 |

---

### Query 5: Display all orders placed by a particular customer (`06_joins.sql`)
* **Concepts**: Multi-table `INNER JOIN` (`orders`, `customers`, `order_items`, `products`), `WHERE`.
```sql
SELECT o.order_id, c.full_name AS customer_name, o.order_date, o.order_status,
       p.product_name, oi.quantity, oi.unit_price, oi.subtotal, o.total_amount AS order_total
FROM orders o
INNER JOIN customers c    ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p     ON oi.product_id = p.product_id
WHERE c.customer_id = 1
ORDER BY o.order_date DESC, oi.order_item_id;
```
* **Expected Output (8 line-item rows across 4 orders)**: Orders `20` (2 items, ₹2,546.00), `13` (2 items, ₹4,796.00), `6` (2 items, ₹26,197.00), and `1` (2 items, ₹67,994.00) for `Aarav Sharma`.

---

### Query 6: Display customer names along with their order IDs (`06_joins.sql`)
* **Concepts**: `LEFT JOIN` (retains customers without orders as `NULL`).
```sql
SELECT c.customer_id, c.full_name AS customer_name, o.order_id, o.order_date, o.order_status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id, o.order_id;
```
* **Expected Output**: **25 rows** (22 matched order rows + 3 rows with `NULL` `order_id` for Customers `14`, `15`, and `16`).

---

### Query 7: Find customers who have never placed an order (`06_joins.sql`)
* **Concepts**: `LEFT JOIN` + `WHERE o.order_id IS NULL` (Anti-Join).
```sql
SELECT c.customer_id, c.full_name, c.email, c.city, c.registration_date, c.account_status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;
```
* **Expected Output (3 rows)**:

| customer_id | full_name | email | city | registration_date | account_status |
|---:|---|---|---|---|---|
| 14 | Pooja Singh | pooja.singh@email.com | Jaipur | 2026-03-20 | ACTIVE |
| 15 | Manish Tiwari | manish.tiwari@email.com | Delhi | 2026-04-10 | INACTIVE |
| 16 | Kavya Krishnan | kavya.krishnan@email.com | Bengaluru | 2026-05-05 | ACTIVE |

---

### Query 8: Display products that have never been purchased (`06_joins.sql`)
* **Concepts**: `INNER JOIN` (`categories`) + `LEFT JOIN` (`order_items`) + `IS NULL`.
```sql
SELECT p.product_id, p.product_name, c.category_name, p.price, p.stock_quantity, p.product_status
FROM products p
INNER JOIN categories c  ON p.category_id = c.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.order_item_id IS NULL
ORDER BY p.product_id;
```
* **Expected Output (3 rows)**:

| product_id | product_name | category_name | price | stock_quantity | product_status |
|---:|---|---|---:|---:|---|
| 24 | Fossil Gen 6 Leather Strap | Accessories | 2299.00 | 14 | AVAILABLE |
| 25 | Wildcraft 35L Laptop Backpack | Accessories | 1999.00 | 19 | AVAILABLE |
| 26 | Belkin USB-C 7-in-1 Hub | Accessories | 4499.00 | 0 | DISCONTINUED |

---

### Query 9: Find the top 5 best-selling products (`07_aggregate_queries.sql`)
* **Concepts**: Multi-table `INNER JOIN`, `SUM()`, `GROUP BY`, `ORDER BY DESC`, `LIMIT 5`.
```sql
SELECT p.product_id, p.product_name, c.category_name,
       SUM(oi.quantity) AS total_units_sold,
       SUM(oi.subtotal) AS total_product_revenue
FROM order_items oi
INNER JOIN orders o     ON oi.order_id = o.order_id
INNER JOIN products p   ON oi.product_id = p.product_id
INNER JOIN categories c ON p.category_id = c.category_id
WHERE o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED')
GROUP BY p.product_id, p.product_name, c.category_name
ORDER BY total_units_sold DESC, total_product_revenue DESC
LIMIT 5;
```
* **Expected Output (5 rows)**:

| product_id | product_name | category_name | total_units_sold | total_product_revenue |
|---:|---|---|---:|---:|
| 15 | Atomic Habits by James Clear | Books | 7 | 3843.00 |
| 12 | Designing Data-Intensive Applications | Books | 4 | 5996.00 |
| 5 | Logitech MX Master 3S Mouse | Electronics | 3 | 26985.00 |
| 7 | Levis 511 Slim Fit Jeans | Clothing | 3 | 8397.00 |
| 8 | Allen Solly Formal Cotton Shirt | Clothing | 3 | 5697.00 |

---

### Query 10: Calculate total revenue generated (`07_aggregate_queries.sql`)
* **Concepts**: `COUNT()`, `SUM()`, `WHERE`.
```sql
SELECT COUNT(payment_id) AS successful_transactions, SUM(payment_amount) AS total_realized_revenue
FROM payments
WHERE payment_status = 'SUCCESS';
```
* **Expected Output (1 row)**:

| successful_transactions | total_realized_revenue |
|---:|---:|
| 17 | 350296.00 |

*(Note: Including Order 18 COD `CONFIRMED` with `PENDING` payment of ₹7,898.00 brings total booked valid order value to ₹358,194.00.)*

---

### Query 11: Calculate monthly sales revenue (`07_aggregate_queries.sql`)
* **Concepts**: `DATE_FORMAT()`, `COUNT()`, `SUM()`, `ROUND(AVG())`, `GROUP BY`, `ORDER BY`.
```sql
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
       COUNT(o.order_id) AS total_orders,
       SUM(o.total_amount) AS monthly_revenue,
       ROUND(AVG(o.total_amount), 2) AS avg_order_value
FROM orders o
WHERE o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED')
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month ASC;
```
* **Expected Output (6 rows)**:

| sales_month | total_orders | monthly_revenue | avg_order_value |
|---|---:|---:|---:|
| 2026-01 | 3 | 102387.00 | 34129.00 |
| 2026-02 | 3 | 43193.00 | 14397.67 |
| 2026-03 | 2 | 41746.00 | 20873.00 |
| 2026-04 | 4 | 60843.00 | 15210.75 |
| 2026-05 | 3 | 40684.00 | 13561.33 |
| 2026-06 | 3 | 69341.00 | 23113.67 |

---

### Query 12: Find the highest-value order (`07_aggregate_queries.sql`)
* **Concepts**: `INNER JOIN`, `ORDER BY DESC`, `LIMIT 1`.
```sql
SELECT o.order_id, c.full_name AS customer_name, o.order_date, o.total_amount, o.order_status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.total_amount DESC
LIMIT 1;
```
* **Expected Output (1 row)**:

| order_id | customer_name | order_date | total_amount | order_status |
|---:|---|---|---:|---|
| 1 | Aarav Sharma | 2026-01-10 11:15:00 | 67994.00 | DELIVERED |

---

### Query 13: Find customers who have placed more than 2 orders (`07_aggregate_queries.sql`)
* **Concepts**: `INNER JOIN`, `COUNT()`, `SUM()`, `GROUP BY`, `HAVING`.
```sql
SELECT c.customer_id, c.full_name, c.city,
       COUNT(o.order_id) AS total_orders,
       SUM(o.total_amount) AS total_order_value
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name, c.city
HAVING COUNT(o.order_id) > 2
ORDER BY total_orders DESC, total_order_value DESC;
```
* **Expected Output (3 rows)**:

| customer_id | full_name | city | total_orders | total_order_value |
|---:|---|---|---:|---:|
| 1 | Aarav Sharma | Bengaluru | 4 | 101533.00 |
| 3 | Rohan Verma | Mumbai | 3 | 49593.00 |
| 2 | Priya Nair | Kochi | 3 | 23690.00 |

---

### Query 14: Calculate total spending by each customer (`07_aggregate_queries.sql`)
* **Concepts**: `LEFT JOIN`, conditional `CASE` inside `COUNT()`/`SUM()`, `COALESCE()`, `GROUP BY`.
* **Expected Output (16 rows)**: Top spenders are Aarav Sharma (₹101,533.00), Sneha Iyer (₹75,796.00), Rohan Verma (₹49,593.00), Ananya Reddy (₹35,449.00), Arjun Deshmukh (₹29,900.00), Priya Nair (₹23,690.00), Divya Menon (₹19,189.00), Meera Joshi (₹15,049.00), Neha Kulkarni (₹6,297.00), Rahul Chatterjee (₹1,698.00), and 6 customers with ₹0.00 (Vikram Patel, Karthik Rao, Siddharth Gupta, Pooja Singh, Manish Tiwari, Kavya Krishnan).

---

### Query 15: Find the most popular product category (`07_aggregate_queries.sql`)
* **Concepts**: 4-table `INNER JOIN`, `SUM()`, `COUNT(DISTINCT)`, `GROUP BY`, `ORDER BY`, `LIMIT 1`.
* **Expected Output (1 row)**:

| category_id | category_name | total_units_sold | orders_containing_category | total_category_sales |
|---:|---|---:|---:|---:|
| 3 | Books | 14 | 7 | 13136.00 |

*(By units sold, `Books` leads with 14 units; by revenue, `Electronics` leads with ₹227,881.00.)*

---

### Query 16: Find products with stock quantity below 5 (`05_basic_queries.sql`)
* **Concepts**: `WHERE stock_quantity < 5`, `CASE` expression, `ORDER BY`.
* **Expected Output (8 rows)**:
  - `11` Fabindia Cotton Kurta Set (`0`, `CRITICAL - OUT OF STOCK`)
  - `26` Belkin USB-C 7-in-1 Hub (`0`, `CRITICAL - OUT OF STOCK`)
  - `10` Woodland Leather Casual Jacket (`2`, `URGENT REORDER`)
  - `22` PowerMax Motorized Treadmill (`2`, `URGENT REORDER`)
  - `3` Sony WH-1000XM5 Headphones (`3`, `URGENT REORDER`)
  - `17` Morphy Richards Espresso Maker (`3`, `URGENT REORDER`)
  - `6` LG 43-inch 4K Smart TV (`4`, `LOW STOCK`)
  - `19` Dyson V8 Cordless Vacuum (`4`, `LOW STOCK`)

---

### Query 17: Display orders with their payment status (`06_joins.sql`)
* **Concepts**: `INNER JOIN` + `LEFT JOIN`, `COALESCE()`.
* **Expected Output (22 rows)**: Every order (`1` through `22`) paired with its payment method (`UPI`, `CREDIT_CARD`, `DEBIT_CARD`, `NET_BANKING`, `CASH_ON_DELIVERY`), payment status (`SUCCESS`, `FAILED`, `PENDING`, `REFUNDED`), and transaction reference.

---

### Query 18: Find orders that have failed payments (`06_joins.sql`)
* **Concepts**: Multi-table `INNER JOIN`, `WHERE payment_status = 'FAILED'`.
* **Expected Output (3 rows)**:

| order_id | customer_name | order_date | total_amount | order_status | payment_method | payment_status |
|---:|---|---|---:|---|---|---|
| 21 | Ananya Reddy | 2026-06-15 18:30:00 | 22999.00 | CANCELLED | CREDIT_CARD | FAILED |
| 17 | Siddharth Gupta | 2026-05-20 21:10:00 | 25898.00 | PENDING | UPI | FAILED |
| 10 | Karthik Rao | 2026-03-22 19:50:00 | 32990.00 | PENDING | NET_BANKING | FAILED |

---

### Query 19: Find customers who have spent more than ₹20,000 (`07_aggregate_queries.sql`)
* **Concepts**: `INNER JOIN`, `SUM()`, `GROUP BY`, `HAVING SUM(o.total_amount) > 20000`.
* **Expected Output (6 rows)**:

| customer_id | full_name | order_count | total_spent |
|---:|---|---:|---:|
| 1 | Aarav Sharma | 4 | 101533.00 |
| 4 | Sneha Iyer | 2 | 75796.00 |
| 3 | Rohan Verma | 3 | 49593.00 |
| 6 | Ananya Reddy | 1 | 35449.00 |
| 9 | Arjun Deshmukh | 1 | 29900.00 |
| 2 | Priya Nair | 3 | 23690.00 |

---

### Query 20: Calculate the average order value (`07_aggregate_queries.sql`)
* **Concepts**: `COUNT()`, `MIN()`, `MAX()`, `AVG()`, `SUM()`.
* **Expected Output (1 row)**:

| valid_order_count | min_order_value | max_order_value | average_order_value | total_valid_order_value |
|---:|---:|---:|---:|---:|
| 18 | 1698.00 | 67994.00 | 19899.67 | 358194.00 |

---

### Query 21: Find the total quantity of products sold in each category (`07_aggregate_queries.sql`)
* **Concepts**: `LEFT JOIN` chain from `categories` (preserves zero-sale categories), `COALESCE()`, `SUM()`, `GROUP BY`.
* **Expected Output (6 rows)**:

| category_id | category_name | total_quantity_sold | total_sales_amount |
|---:|---|---:|---:|
| 3 | Books | 14 | 13136.00 |
| 2 | Clothing | 11 | 27889.00 |
| 1 | Electronics | 8 | 227881.00 |
| 5 | Sports | 8 | 14292.00 |
| 4 | Home Appliances | 6 | 74996.00 |
| 6 | Accessories | 0 | 0.00 |

---

### Query 22: Display the latest 10 orders (`05_basic_queries.sql`)
* **Concepts**: `INNER JOIN`, `ORDER BY order_date DESC`, `LIMIT 10`.
* **Expected Output (10 rows)**: Orders `22` down to `13` in reverse chronological order (`2026-06-20` back to `2026-04-18`).

---

### Query 23: Find the customer who has spent the most money (`07_aggregate_queries.sql`)
* **Concepts**: `INNER JOIN`, `SUM()`, `GROUP BY`, `ORDER BY DESC`, `LIMIT 1`.
* **Expected Output (1 row)**:

| customer_id | full_name | city | total_valid_orders | total_spent |
|---:|---|---|---:|---:|
| 1 | Aarav Sharma | Bengaluru | 4 | 101533.00 |

---

### Query 24: Find products whose price is above their category's average product price (`08_subqueries.sql`)
* **Concepts**: **Correlated Subquery** with `AVG()`.
* **Expected Output (9 rows)**:

| product_id | product_name | category_name | price | category_avg_price |
|---:|---|---|---:|---:|
| 26 | Belkin USB-C 7-in-1 Hub | Accessories | 4499.00 | 2932.33 |
| 12 | Designing Data-Intensive Applications | Books | 1499.00 | 1036.50 |
| 13 | SQL Performance Explained | Books | 1199.00 | 1036.50 |
| 10 | Woodland Leather Casual Jacket | Clothing | 6499.00 | 3059.00 |
| 1 | Lenovo IdeaPad Slim 5 Laptop | Electronics | 58999.00 | 30647.00 |
| 4 | Apple iPad 10th Gen Tablet | Electronics | 34900.00 | 30647.00 |
| 6 | LG 43-inch 4K Smart TV | Electronics | 32990.00 | 30647.00 |
| 19 | Dyson V8 Cordless Vacuum | Home Appliances | 29900.00 | 14924.50 |
| 22 | PowerMax Motorized Treadmill | Sports | 28999.00 | 8824.00 |

---

### Query 25: Calculate percentage contribution of each category to total sales (`08_subqueries.sql`)
* **Concepts**: **CTE (`WITH`)**, Window Function `SUM(...) OVER ()`, `NULLIF()`, `ROUND()`.
* **Expected Output (6 rows)**:

| category_id | category_name | category_revenue | grand_total_sales | revenue_share_pct |
|---:|---|---:|---:|---:|
| 1 | Electronics | 227881.00 | 358194.00 | 63.62 |
| 4 | Home Appliances | 74996.00 | 358194.00 | 20.94 |
| 2 | Clothing | 27889.00 | 358194.00 | 7.79 |
| 5 | Sports | 14292.00 | 358194.00 | 3.99 |
| 3 | Books | 13136.00 | 358194.00 | 3.67 |
| 6 | Accessories | 0.00 | 358194.00 | 0.00 |

---

## Part B: Indexing & Query Optimization Guide (`12_indexes.sql`)

### What Is a B-Tree Index?
An index is a sorted data structure (B-Tree in InnoDB) stored alongside the table that lets MySQL locate matching rows in $O(\log N)$ lookups instead of scanning all $N$ rows sequentially (`type = ALL`).

### Avoiding Duplicate Indexes
In MySQL InnoDB:
- `PRIMARY KEY` columns automatically have a clustered index.
- `UNIQUE` constraints (`customers.email`, `categories.category_name`, `payments.transaction_reference`) automatically create unique secondary indexes.
- `FOREIGN KEY` constraints (`products.category_id`, `orders.customer_id`, `order_items.product_id`, `payments.order_id`) automatically create secondary indexes in InnoDB if none exist.

Therefore, `12_indexes.sql` adds explicit indexes only where needed:
- `idx_products_name` on `products(product_name)`
- `idx_orders_order_date` on `orders(order_date)`
- `idx_orders_customer_date` on `orders(customer_id, order_date DESC)`
- `idx_payments_status_date` on `payments(payment_status, payment_date)`

### Read vs. Write Trade-Off
- **Reads (`SELECT`, `JOIN`, `ORDER BY`)**: Significantly faster because MySQL reads far fewer pages.
- **Writes (`INSERT`, `UPDATE`, `DELETE`)**: Slightly slower because MySQL must update every B-Tree index whenever an indexed column changes.
- **When to avoid indexes**: Tiny lookup tables (`categories`), columns with very low cardinality (`account_status` with only 2 values), and columns rarely used in `WHERE`/`JOIN`/`ORDER BY`.
