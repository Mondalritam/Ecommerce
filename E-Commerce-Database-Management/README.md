# E-Commerce Database Management System (MySQL 8.0+)

A purely SQL-based relational database project built using **MySQL 8.0+** to simulate the backend data layer of an online shopping platform. Designed at a beginner-to-intermediate level for **campus recruitment (CTS) technical interviews**, it demonstrates database normalization, constraints, CRUD operations, joins, aggregations, subqueries, CTEs, window functions, views, stored procedures, ACID transactions, and query optimization with indexes.

---

## 1. Project Objectives

- Design a **3NF normalized relational database** (`ecommerce_management`) with strict data integrity constraints.
- Manage customers, categories, product inventory, multi-item orders, and payment attempts end-to-end in pure SQL.
- Demonstrate core and intermediate SQL querying skills (25 practical business queries, joins, subqueries, CTEs, window functions).
- Implement safe **order placement and cancellation workflows** using `START TRANSACTION`, `COMMIT`, `ROLLBACK`, row locking (`FOR UPDATE`), and stored procedures.
- Analyze query performance using B-Tree indexes and `EXPLAIN`.

---

## 2. Technologies Used

| Component | Technology |
|---|---|
| RDBMS | MySQL 8.0+ (InnoDB Storage Engine) |
| Query Language | SQL (DDL, DML, DQL, TCL) |
| Client Tools | MySQL Workbench / MySQL Command Line Client (`mysql`) |
| Architecture | Pure SQL-only database project (no external backend/ORM/frontend) |

---

## 3. Project Folder Structure

```text
E-Commerce-Database-Management/
│
├── database/
│   ├── 01_create_database.sql       # Creates ecommerce_management database
│   ├── 02_create_tables.sql         # 6 normalized tables with PK, FK, UNIQUE, CHECK, DEFAULT
│   ├── 03_insert_sample_data.sql    # 16 customers, 6 categories, 26 products, 22 orders, 42 items, 22 payments
│   ├── 04_crud_operations.sql       # CREATE, ALTER, DROP, INSERT, SELECT, UPDATE, safe DELETE & FK demo
│   ├── 05_basic_queries.sql         # Filtering, sorting, DISTINCT, CASE, COALESCE, string/date functions
│   ├── 06_joins.sql                 # INNER, LEFT, RIGHT, and SELF JOINs
│   ├── 07_aggregate_queries.sql     # COUNT, SUM, AVG, MIN, MAX, GROUP BY, HAVING
│   ├── 08_subqueries.sql            # Single/multi-row, correlated, EXISTS/NOT EXISTS, CTEs, Window Functions
│   ├── 09_views.sql                 # 5 reusable reporting views
│   ├── 10_transactions.sql          # ACID order placement, cancellation, and ROLLBACK demo
│   ├── 11_stored_procedures.sql     # 6 stored procedures including PlaceOrder() and CancelOrder()
│   ├── 12_indexes.sql               # B-Tree indexes (without duplicates) + EXPLAIN analysis
│   ├── 13_reports.sql               # Executive KPI, payment breakdown, inventory health, MoM trend reports
│   └── 14_testing_scenarios.sql     # 15 positive and negative validation/integrity tests
│
├── documentation/
│   ├── database_schema.md           # Full schema specs, relationships, and 1NF/2NF/3NF normalization
│   ├── sql_concepts.md              # All 25 Important Queries with SQL, concepts, and expected outputs
│   ├── interview_qa.md              # CTS interview Q&A grounded in this project
│   └── er_diagram.png               # Visual Entity-Relationship Diagram
│
├── screenshots/
│   └── README.md                    # Guide for capturing MySQL Workbench execution screenshots
│
└── README.md
```

---

## 4. Database Architecture & Schema

The `ecommerce_management` schema models the complete e-commerce lifecycle across **6 core InnoDB tables**:

1. **`customers`** — Customer profiles, contact info, city, registration date, and `ACTIVE`/`INACTIVE` status.
2. **`categories`** — Distinct product categories (`Electronics`, `Clothing`, `Books`, `Home Appliances`, `Sports`, `Accessories`).
3. **`products`** — Catalog items linked to `categories`, enforcing `price > 0`, `stock_quantity >= 0`, and `AVAILABLE`/`OUT_OF_STOCK`/`DISCONTINUED` status.
4. **`orders`** — Customer order headers (`PENDING`, `CONFIRMED`, `SHIPPED`, `DELIVERED`, `CANCELLED`) with `order_date` and `total_amount`.
5. **`order_items`** — Bridge table resolving the `M:N` relationship between `orders` and `products`. Snapshots `unit_price` at purchase time and enforces `subtotal = ROUND(quantity * unit_price, 2)`.
6. **`payments`** — Payment records linked `1:N` to `orders`, tracking `payment_method` (`UPI`, `CREDIT_CARD`, `DEBIT_CARD`, `NET_BANKING`, `CASH_ON_DELIVERY`), `payment_status` (`PENDING`, `SUCCESS`, `FAILED`, `REFUNDED`), and unique `transaction_reference`.

### Entity-Relationship Diagram

![E-Commerce Database ER Diagram](./documentation/er_diagram.png)

### Key Entity Relationships

- `customers` **1 : N** `orders` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`)
- `categories` **1 : N** `products` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`)
- `orders` **1 : N** `order_items` (`ON DELETE CASCADE`, `ON UPDATE CASCADE`)
- `products` **1 : N** `order_items` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`)
- `orders` **1 : N** `payments` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`)

For detailed column definitions and the **1NF $\rightarrow$ 2NF $\rightarrow$ 3NF** normalization walkthrough, see [`documentation/database_schema.md`](./documentation/database_schema.md).

---

## 5. SQL Concepts Demonstrated

- **DDL & Constraints**: `CREATE`, `ALTER`, `DROP`, `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `DEFAULT`, `CHECK`.
- **CRUD Operations**: Full `INSERT`, `SELECT`, `UPDATE`, and FK-safe `DELETE` workflows (`04_crud_operations.sql`).
- **Joins**: `INNER JOIN`, `LEFT JOIN` (anti-joins for customers without orders & unpurchased products), `RIGHT JOIN`, and `SELF JOIN` (`06_joins.sql`).
- **Aggregations & Grouping**: `COUNT()`, `SUM()`, `AVG()`, `MIN()`, `MAX()`, `GROUP BY`, `HAVING`, `ORDER BY`, `LIMIT` (`07_aggregate_queries.sql`).
- **Subqueries, CTEs & Window Functions**: Single-row, multi-row (`IN` / `NOT IN`), correlated subqueries (`EXISTS` / `NOT EXISTS` / category average comparison), `WITH` CTEs, and `ROW_NUMBER()`, `RANK()`, `DENSE_RANK()`, `LAG()` (`08_subqueries.sql`, `13_reports.sql`).
- **Views**: `available_products_view`, `customer_order_summary_view`, `order_details_view`, `successful_payments_view`, `monthly_sales_view` (`09_views.sql`).
- **Transactions**: Atomic order placement and cancellation using `START TRANSACTION`, `COMMIT`, `ROLLBACK`, and `SELECT ... FOR UPDATE` (`10_transactions.sql`).
- **Stored Procedures**: `GetCustomerOrders`, `GetProductDetails`, `GetMonthlySales`, `GetTopSellingProducts`, `PlaceOrder`, and `CancelOrder` (`11_stored_procedures.sql`).
- **Indexing & Optimization**: Targeted B-Tree indexes (avoiding duplicates with PK/UK/FK indexes) verified via `EXPLAIN` (`12_indexes.sql`).

---

## 6. Sample Queries & Expected Outputs

All **25 Important Queries** with complete SQL statements, concept explanations, and expected outputs are documented in [`documentation/sql_concepts.md`](./documentation/sql_concepts.md). Highlights include:

### Monthly Sales Revenue (Query 11)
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
| sales_month | total_orders | monthly_revenue | avg_order_value |
|---|---:|---:|---:|
| 2026-01 | 3 | 102387.00 | 34129.00 |
| 2026-02 | 3 | 43193.00 | 14397.67 |
| 2026-03 | 2 | 41746.00 | 20873.00 |
| 2026-04 | 4 | 60843.00 | 15210.75 |
| 2026-05 | 3 | 40684.00 | 13561.33 |
| 2026-06 | 3 | 69341.00 | 23113.67 |

### Category Contribution to Total Sales (Query 25)
```sql
WITH category_sales AS (
    SELECT c.category_id, c.category_name,
           COALESCE(SUM(CASE WHEN o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED') THEN oi.subtotal END), 0.00) AS category_revenue
    FROM categories c
    LEFT JOIN products p     ON c.category_id = p.category_id
    LEFT JOIN order_items oi ON p.product_id = oi.product_id
    LEFT JOIN orders o       ON oi.order_id = o.order_id
    GROUP BY c.category_id, c.category_name
)
SELECT category_id, category_name, category_revenue,
       SUM(category_revenue) OVER () AS grand_total_sales,
       ROUND((category_revenue / NULLIF(SUM(category_revenue) OVER (), 0)) * 100, 2) AS revenue_share_pct
FROM category_sales
ORDER BY category_revenue DESC, category_id ASC;
```
| category_id | category_name | category_revenue | grand_total_sales | revenue_share_pct |
|---:|---|---:|---:|---:|
| 1 | Electronics | 227881.00 | 358194.00 | 63.62 |
| 4 | Home Appliances | 74996.00 | 358194.00 | 20.94 |
| 2 | Clothing | 27889.00 | 358194.00 | 7.79 |
| 5 | Sports | 14292.00 | 358194.00 | 3.99 |
| 3 | Books | 13136.00 | 358194.00 | 3.67 |
| 6 | Accessories | 0.00 | 358194.00 | 0.00 |

---

## 7. How to Execute in MySQL Workbench / CLI

### Option A: MySQL Workbench
1. Open **MySQL Workbench** and connect to your local **MySQL 8.0+** instance.
2. Open and execute each script inside `database/` **in numerical order** (`01` through `13`):
   - `01_create_database.sql`
   - `02_create_tables.sql`
   - `03_insert_sample_data.sql`
   - `04_crud_operations.sql` through `13_reports.sql`
3. Use the **Lightning Bolt** icon (*Execute the selected portion or everything*) on each script.

### Option B: MySQL Command Line Client
From the `E-Commerce-Database-Management/` directory:
```bash
mysql -u root -p < database/01_create_database.sql
mysql -u root -p < database/02_create_tables.sql
mysql -u root -p < database/03_insert_sample_data.sql
mysql -u root -p < database/04_crud_operations.sql
mysql -u root -p < database/05_basic_queries.sql
mysql -u root -p < database/06_joins.sql
mysql -u root -p < database/07_aggregate_queries.sql
mysql -u root -p < database/08_subqueries.sql
mysql -u root -p < database/09_views.sql
mysql -u root -p < database/10_transactions.sql
mysql -u root -p < database/11_stored_procedures.sql
mysql -u root -p < database/12_indexes.sql
mysql -u root -p < database/13_reports.sql
```

---

## 8. Testing Instructions

Run [`database/14_testing_scenarios.sql`](./database/14_testing_scenarios.sql) after scripts `01`–`12` to verify all **15 test scenarios**:
- **Positive tests** (valid inserts, `PlaceOrder()` stock deduction, `CancelOrder()` stock restoration, order total audit, payment updates, transaction `ROLLBACK`) execute automatically and clean up test artifacts at the end.
- **Negative tests** (duplicate email `Error 1062`, negative price `Error 3819`, insufficient stock `SQLSTATE '45000'`, double cancellation prevention, FK delete restriction `Error 1451`) are included as commented blocks so you can uncomment and run each one individually to observe MySQL's error enforcement.

---

## 9. Project Limitations

- **Educational Scope**: This is an educational SQL-only database project intended for learning and technical interview demonstration—it is **not** a production-ready e-commerce platform.
- **Single-Currency & Flat Shipping/Tax**: Prices are modeled in INR (`₹`) without multi-currency conversion, GST/tax breakdowns, coupon discounts, or shipping fee tables.
- **No Application Tier**: Authentication hashing, payment gateway webhooks, and cart sessions belong to an application backend and are intentionally omitted.
- **Single-Item Stored Procedure**: `PlaceOrder(customer_id, product_id, quantity)` demonstrates single-product transactional ordering; multi-product transactional ordering is demonstrated in `10_transactions.sql`.

---

## 10. Possible Future Enhancements

- Add `shopping_cart` and `wishlist` tables for pre-order customer browsing.
- Add `order_status_history` audit table populated automatically via `AFTER UPDATE` triggers on `orders`.
- Support discount `coupons`, tax rates, and multi-warehouse inventory tracking.
- Add `product_reviews` with rating `CHECK (rating BETWEEN 1 AND 5)` and verified-purchase validation.
- Implement a JSON or normalized `multi_item_place_order` procedure for variable-length cart checkouts.

---

## 11. Interview Preparation

Review [`documentation/interview_qa.md`](./documentation/interview_qa.md) for 12 targeted CTS interview questions and answers based directly on this schema and SQL implementation.
