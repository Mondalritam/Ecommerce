-- ============================================================================
-- File: 06_joins.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Demonstrates INNER JOIN, LEFT JOIN, RIGHT JOIN, and SELF JOIN
--          across customers, orders, order_items, products, and payments.
--          Includes Important Queries: #5, #6, #7, #8, #17, #18.
-- ============================================================================

USE ecommerce_management;

-- ----------------------------------------------------------------------------
-- Query 5: Display all orders placed by a particular customer (customer_id = 1).
-- Concepts: INNER JOIN across customers, orders, order_items, products
-- ----------------------------------------------------------------------------
SELECT
    o.order_id,
    c.full_name AS customer_name,
    o.order_date,
    o.order_status,
    p.product_name,
    oi.quantity,
    oi.unit_price,
    oi.subtotal,
    o.total_amount AS order_total
FROM orders o
INNER JOIN customers c    ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p     ON oi.product_id = p.product_id
WHERE c.customer_id = 1
ORDER BY o.order_date DESC, oi.order_item_id;

-- ----------------------------------------------------------------------------
-- Query 6: Display customer names along with their order IDs.
-- Concepts: LEFT JOIN (shows all customers, even those without orders, with NULL order_id)
-- Note: Use INNER JOIN if you only want customers who have placed at least one order.
-- ----------------------------------------------------------------------------
SELECT
    c.customer_id,
    c.full_name AS customer_name,
    o.order_id,
    o.order_date,
    o.order_status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
ORDER BY c.customer_id, o.order_id;

-- ----------------------------------------------------------------------------
-- Query 7: Find customers who have never placed an order.
-- Concepts: LEFT JOIN + IS NULL anti-join pattern
-- ----------------------------------------------------------------------------
SELECT
    c.customer_id,
    c.full_name,
    c.email,
    c.city,
    c.registration_date,
    c.account_status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- ----------------------------------------------------------------------------
-- Query 8: Display products that have never been purchased.
-- Concepts: LEFT JOIN (products -> order_items) + IS NULL
-- ----------------------------------------------------------------------------
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.stock_quantity,
    p.product_status
FROM products p
INNER JOIN categories c   ON p.category_id = c.category_id
LEFT JOIN order_items oi  ON p.product_id = oi.product_id
WHERE oi.order_item_id IS NULL
ORDER BY p.product_id;

-- ----------------------------------------------------------------------------
-- Query 17: Display orders with their payment status.
-- Concepts: INNER JOIN + LEFT JOIN (handles orders even if payment wasn't recorded yet)
-- ----------------------------------------------------------------------------
SELECT
    o.order_id,
    c.full_name AS customer_name,
    o.order_date,
    o.total_amount,
    o.order_status,
    COALESCE(p.payment_method, 'NOT_INITIATED') AS payment_method,
    COALESCE(p.payment_status, 'UNPAID')        AS payment_status,
    p.transaction_reference
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN payments p   ON o.order_id = p.order_id
ORDER BY o.order_id;

-- ----------------------------------------------------------------------------
-- Query 18: Find orders that have failed payments.
-- Concepts: INNER JOIN + WHERE filtering on payment_status = 'FAILED'
-- ----------------------------------------------------------------------------
SELECT
    o.order_id,
    c.full_name AS customer_name,
    c.email,
    o.order_date,
    o.total_amount,
    o.order_status,
    p.payment_method,
    p.payment_status,
    p.transaction_reference
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
INNER JOIN payments p  ON o.order_id = p.order_id
WHERE p.payment_status = 'FAILED'
ORDER BY o.order_date DESC;

-- ----------------------------------------------------------------------------
-- Additional Join Demonstrations: RIGHT JOIN and SELF JOIN
-- ----------------------------------------------------------------------------

-- A. RIGHT JOIN: Show all categories and any products under them
-- (Right table `categories` preserves every category even if empty)
SELECT
    p.product_id,
    p.product_name,
    c.category_id,
    c.category_name
FROM products p
RIGHT JOIN categories c ON p.category_id = c.category_id
ORDER BY c.category_id, p.product_id;

-- B. SELF JOIN: Find pairs of customers living in the same city
-- Useful for regional marketing or combined delivery hub planning.
-- `c1.customer_id < c2.customer_id` prevents duplicate/mirrored pairs and self-matches.
SELECT
    c1.city,
    c1.customer_id AS customer_1_id,
    c1.full_name   AS customer_1_name,
    c2.customer_id AS customer_2_id,
    c2.full_name   AS customer_2_name
FROM customers c1
INNER JOIN customers c2
    ON c1.city = c2.city
   AND c1.customer_id < c2.customer_id
ORDER BY c1.city, c1.customer_id, c2.customer_id;
