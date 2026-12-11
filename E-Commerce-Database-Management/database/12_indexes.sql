-- ============================================================================
-- File: 12_indexes.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Creates B-Tree indexes on high-frequency lookup/filter columns,
--          explains implicit constraint indexes to avoid duplicates, and
--          demonstrates query execution plans using EXPLAIN.
-- ============================================================================

USE ecommerce_management;

-- ============================================================================
-- Understanding Implicit vs. Explicit Indexes in MySQL InnoDB:
-- In MySQL 8.0 (InnoDB), the following columns ALREADY have automatic indexes:
--   1. All PRIMARY KEY columns (clustered index).
--   2. UNIQUE constraints:
--      - customers(email)               -> uq_customers_email (already indexed!)
--      - categories(category_name)      -> uq_categories_name
--      - order_items(order_id, product_id) -> uq_order_items_order_product
--      - payments(transaction_reference)-> uq_payments_tx_ref
--   3. FOREIGN KEY constraints in InnoDB automatically create an index on the
--      referencing column if no suitable index already exists:
--      - products(category_id)          -> fk_products_category
--      - orders(customer_id)            -> fk_orders_customer
--      - order_items(order_id)          -> covered by leftmost prefix of uq_order_items_order_product
--      - order_items(product_id)        -> fk_order_items_product
--      - payments(order_id)             -> fk_payments_order
--
-- Therefore, to AVOID unnecessary duplicate indexes (which slow down INSERT,
-- UPDATE, and DELETE operations and waste disk/RAM), we inspect existing indexes
-- and create explicit indexes ONLY where none exist or where a composite/covering
-- index provides real query speedup.
-- ============================================================================

-- Inspect existing automatic indexes before adding new ones
SHOW INDEX FROM customers;
SHOW INDEX FROM products;
SHOW INDEX FROM orders;
SHOW INDEX FROM order_items;
SHOW INDEX FROM payments;

-- ============================================================================
-- EXPLAIN BEFORE creating explicit non-FK indexes
-- ============================================================================

-- 1. Product name lookup (currently performs full table scan: type = ALL)
EXPLAIN
SELECT product_id, product_name, price, stock_quantity
FROM products
WHERE product_name = 'Sony WH-1000XM5 Headphones';

-- 2. Date-range sales query on orders (currently performs full table scan: type = ALL)
EXPLAIN
SELECT order_id, customer_id, order_date, total_amount, order_status
FROM orders
WHERE order_date >= '2026-03-01' AND order_date < '2026-04-01';

-- ============================================================================
-- CREATE EXPLICIT INDEXES (No Duplicates!)
-- ============================================================================

-- 1. Product name lookup index (supports exact match and prefix LIKE 'Sony%')
CREATE INDEX idx_products_name
    ON products (product_name);

-- 2. Orders order_date index (supports monthly reports & latest 10 orders sorting)
CREATE INDEX idx_orders_order_date
    ON orders (order_date);

-- 3. Composite index for filtering customer orders sorted by date (covers customer_id + order_date)
CREATE INDEX idx_orders_customer_date
    ON orders (customer_id, order_date DESC);

-- 4. Composite index on payments for fast payment_status reporting
CREATE INDEX idx_payments_status_date
    ON payments (payment_status, payment_date);

-- ============================================================================
-- EXPLAIN AFTER creating explicit indexes
-- ============================================================================

-- 1. Product name lookup now uses idx_products_name (type = ref)
EXPLAIN
SELECT product_id, product_name, price, stock_quantity
FROM products
WHERE product_name = 'Sony WH-1000XM5 Headphones';

-- 2. Date-range query now uses idx_orders_order_date (type = range)
EXPLAIN
SELECT order_id, customer_id, order_date, total_amount, order_status
FROM orders
WHERE order_date >= '2026-03-01' AND order_date < '2026-04-01';

-- 3. Unique index lookup on customer email (uses uq_customers_email, type = const)
EXPLAIN
SELECT customer_id, full_name, account_status
FROM customers
WHERE email = 'aarav.sharma@email.com';

-- 4. FK index lookup on products(category_id) (uses fk_products_category, type = ref)
EXPLAIN
SELECT product_id, product_name, price
FROM products
WHERE category_id = 1;

-- 5. FK index lookup on order_items(product_id) (uses fk_order_items_product, type = ref)
EXPLAIN
SELECT order_id, quantity, subtotal
FROM order_items
WHERE product_id = 15;

-- 6. FK index lookup on payments(order_id) (uses fk_payments_order, type = ref)
EXPLAIN
SELECT payment_id, payment_method, payment_status, payment_amount
FROM payments
WHERE order_id = 1;

-- ============================================================================
-- When Should Indexes Be Avoided?
-- 1. Very small tables (e.g., `categories` with 6 rows): full scan is faster
--    than reading an index page plus a data page.
-- 2. Columns with very low cardinality (e.g., `account_status` with only 2 values)
--    unless combined in a composite index or querying a rare skew (<5% of rows).
-- 3. Write-heavy tables where extra indexes slow down INSERT/UPDATE/DELETE
--    because every B-Tree index must also be updated on writes.
-- ============================================================================
