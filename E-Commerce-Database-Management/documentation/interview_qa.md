# SQL Interview Preparation Q&A (Campus Recruitment — CTS)

Curated technical interview questions and concise, accurate answers directly grounded in this **E-Commerce Database Management System** project.

---

### 1. Why did you store `unit_price` inside `order_items` when `price` already exists in `products`?
Product prices change over time due to discounts or inflation. If `order_items` relied on `products.price` dynamically, raising a laptop's price today would retroactively alter historical invoices and payment totals from 6 months ago. Storing `unit_price` in `order_items` snapshots the exact price at the time of purchase.

### 2. Why do we need an `order_items` table instead of putting `product_id` in `orders`?
`orders` and `products` have a **Many-to-Many (`M:N`)** relationship: one order can contain multiple products, and one product can appear in many orders. Relational databases cannot represent `M:N` directly without violating 1NF (comma-separated values) or duplicating order headers. `order_items` decomposes `M:N` into two `1:N` relationships (`orders -> order_items` and `products -> order_items`).

### 3. Explain `ON DELETE RESTRICT` vs. `ON DELETE CASCADE` in your schema.
* **`ON DELETE RESTRICT`** (used on `orders.customer_id`, `order_items.product_id`, `products.category_id`, `payments.order_id`): Prevents deleting a parent record if child rows exist. For example, you cannot delete a customer who has placed orders (MySQL raises Error `1451`), protecting financial audit trails. Instead, you deactivate them (`account_status = 'INACTIVE'`).
* **`ON DELETE CASCADE`** (used on `order_items.order_id`): Automatically deletes child `order_items` rows if their parent order row is deleted, since line items have no meaning without an order.

### 4. What is the difference between `WHERE` and `HAVING`?
* `WHERE` filters **individual rows before** `GROUP BY` aggregation runs (e.g., `WHERE o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED')`). It cannot use aggregate functions like `SUM()`.
* `HAVING` filters **grouped results after** `GROUP BY` and aggregation run (e.g., `HAVING COUNT(o.order_id) > 2` or `HAVING SUM(o.total_amount) > 20000`).

### 5. Explain `INNER JOIN`, `LEFT JOIN`, `RIGHT JOIN`, and `SELF JOIN` using examples from this project.
* **`INNER JOIN`**: Returns only matching rows in both tables (e.g., orders matched to their customers).
* **`LEFT JOIN`**: Returns all rows from the left table and matching rows from the right table, or `NULL` when unmatched (e.g., finding customers who have never placed an order using `LEFT JOIN orders ... WHERE o.order_id IS NULL`).
* **`RIGHT JOIN`**: Preserves all rows from the right table (e.g., listing all categories even if no products exist in a category).
* **`SELF JOIN`**: Joins a table to itself (e.g., pairing customers in `customers` who live in the same `city` with `c1.customer_id < c2.customer_id`).

### 6. Why is `NOT EXISTS` often safer than `NOT IN`?
If the subquery inside `NOT IN (...)` returns even a single `NULL` value, SQL's three-valued logic evaluates the entire `NOT IN` condition to `UNKNOWN`, returning zero rows. `NOT EXISTS` checks row existence (`TRUE`/`FALSE`) and is unaffected by `NULL` values. (When using `NOT IN`, we explicitly add `WHERE col IS NOT NULL`.)

### 7. What is the difference between `ROW_NUMBER()`, `RANK()`, and `DENSE_RANK()`?
When two customers tie for the same `total_spent`:
* `ROW_NUMBER()` assigns distinct sequential numbers (`1, 2, 3, 4`).
* `RANK()` gives ties the same rank and skips the next number (`1, 2, 2, 4`).
* `DENSE_RANK()` gives ties the same rank without gaps (`1, 2, 2, 3`).

### 8. How do Transactions (`START TRANSACTION`, `COMMIT`, `ROLLBACK`) protect inventory during order placement?
Placing an order spans multiple tables (`orders`, `order_items`, `products`, `payments`). Wrapping them in a transaction guarantees **Atomicity**: if payment fails or stock is insufficient, `ROLLBACK` undoes every change so no orphan order or negative inventory is left behind. Using `SELECT ... FOR UPDATE` locks the product row during the check so two concurrent users cannot buy the last unit simultaneously.

### 9. How does `CancelOrder` prevent restoring inventory multiple times?
Inside a transaction, `CancelOrder` locks the `orders` row with `SELECT order_status INTO v_order_status FROM orders WHERE order_id = p_order_id FOR UPDATE;`. If `v_order_status` is already `'CANCELLED'` (or `'DELIVERED'`), it rolls back and raises `SIGNAL SQLSTATE '45000'`, preventing repeated cancellations from inflating `stock_quantity`.

### 10. What are the benefits of Views and Stored Procedures?
* **Views** (like `customer_order_summary_view`) are saved `SELECT` queries that act like virtual tables—simplifying complex joins, enforcing consistent revenue formulas, and hiding sensitive columns.
* **Stored Procedures** (like `PlaceOrder`) store pre-compiled SQL logic with parameters, `IF/ELSE` validation, error handlers, and transactions directly inside the database server.

### 11. What is a Correlated Subquery? Give an example from your project.
A correlated subquery references a column from the outer query and runs once per outer row. In **Query 24**, the inner subquery `SELECT AVG(p2.price) FROM products p2 WHERE p2.category_id = p1.category_id` calculates the average price specifically for each product `p1`'s category.

### 12. When should you avoid adding an index?
Avoid indexing very small tables, low-cardinality columns (like `account_status` with only `ACTIVE`/`INACTIVE`), or write-heavy tables where extra B-Tree maintenance slows down `INSERT`/`UPDATE`/`DELETE`. Also avoid duplicate indexes on columns already covered by `PRIMARY KEY`, `UNIQUE`, or `FOREIGN KEY` constraints.
