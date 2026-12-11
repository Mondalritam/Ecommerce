-- ============================================================================
-- File: 05_basic_queries.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Covers basic SELECT queries, filtering, sorting, DISTINCT, LIMIT,
--          string/date functions, CASE expressions, COALESCE & NULL handling.
--          Includes Important Queries: #1, #2, #3, #4, #16, #22.
-- ============================================================================

USE ecommerce_management;

-- ----------------------------------------------------------------------------
-- Query 1: Display all available products.
-- Concepts: SELECT, WHERE, multiple conditions (AND), ORDER BY
-- ----------------------------------------------------------------------------
SELECT
    product_id,
    product_name,
    price,
    stock_quantity,
    product_status
FROM products
WHERE product_status = 'AVAILABLE'
  AND stock_quantity > 0
ORDER BY product_id;

-- ----------------------------------------------------------------------------
-- Query 2: Find products belonging to a particular category (e.g., 'Electronics').
-- Concepts: INNER JOIN, WHERE filtering on category_name, ORDER BY
-- ----------------------------------------------------------------------------
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.stock_quantity,
    p.product_status
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
WHERE c.category_name = 'Electronics'
ORDER BY p.price DESC;

-- ----------------------------------------------------------------------------
-- Query 3: Display products priced above ₹10,000.
-- Concepts: Comparison operator (>), ORDER BY
-- ----------------------------------------------------------------------------
SELECT
    product_id,
    product_name,
    price,
    stock_quantity
FROM products
WHERE price > 10000.00
ORDER BY price DESC;

-- ----------------------------------------------------------------------------
-- Query 4: Find the 5 most expensive products.
-- Concepts: ORDER BY DESC, LIMIT
-- ----------------------------------------------------------------------------
SELECT
    product_id,
    product_name,
    price,
    stock_quantity
FROM products
ORDER BY price DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Query 16: Find products with stock quantity below 5.
-- Concepts: WHERE (<), ORDER BY, CASE for stock alert severity
-- ----------------------------------------------------------------------------
SELECT
    product_id,
    product_name,
    stock_quantity,
    product_status,
    CASE
        WHEN stock_quantity = 0 THEN 'CRITICAL - OUT OF STOCK'
        WHEN stock_quantity <= 2 THEN 'URGENT REORDER'
        ELSE 'LOW STOCK'
    END AS inventory_alert
FROM products
WHERE stock_quantity < 5
ORDER BY stock_quantity ASC, product_id ASC;

-- ----------------------------------------------------------------------------
-- Query 22: Display the latest 10 orders.
-- Concepts: INNER JOIN, ORDER BY DATETIME DESC, LIMIT
-- ----------------------------------------------------------------------------
SELECT
    o.order_id,
    c.full_name AS customer_name,
    o.order_date,
    o.total_amount,
    o.order_status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date DESC
LIMIT 10;

-- ----------------------------------------------------------------------------
-- Additional Required Concept Demonstrations:
-- DISTINCT, String Functions, Date Functions, CASE, COALESCE, NULL Handling
-- ----------------------------------------------------------------------------

-- A. DISTINCT: List unique customer cities
SELECT DISTINCT city
FROM customers
WHERE city IS NOT NULL
ORDER BY city;

-- B. String Functions & COALESCE (NULL handling):
-- Format customer contact directory cleanly
SELECT
    customer_id,
    UPPER(full_name) AS customer_name_upper,
    LOWER(email) AS email_normalized,
    COALESCE(phone, 'Not Provided') AS contact_phone,
    CONCAT(city, ' (', account_status, ')') AS location_and_status
FROM customers
ORDER BY customer_id;

-- C. Date & Time Functions:
-- Show order age and formatted month/year
SELECT
    order_id,
    DATE(order_date) AS order_day,
    DATE_FORMAT(order_date, '%b %Y') AS order_month,
    DAYNAME(order_date) AS day_of_week,
    order_status
FROM orders
ORDER BY order_date DESC
LIMIT 8;

-- D. CASE Statement: Categorize products into Price Tiers
SELECT
    product_id,
    product_name,
    price,
    CASE
        WHEN price >= 25000 THEN 'Premium'
        WHEN price >= 5000  THEN 'Mid-Range'
        ELSE 'Budget'
    END AS price_tier
FROM products
ORDER BY price DESC;
