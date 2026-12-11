-- ============================================================================
-- File: 07_aggregate_queries.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Demonstrates COUNT(), SUM(), AVG(), MIN(), MAX(), GROUP BY, HAVING,
--          ORDER BY, and LIMIT for business analytics.
--          Includes Important Queries: #9, #10, #11, #12, #13, #14, #15, #19, #20, #21, #23.
-- ============================================================================

USE ecommerce_management;

-- ----------------------------------------------------------------------------
-- Query 9: Find the top 5 best-selling products (by units sold in valid orders).
-- Concepts: INNER JOIN, SUM(), COUNT(), GROUP BY, ORDER BY DESC, LIMIT
-- Note: Excludes CANCELLED orders and PENDING orders with failed payments.
-- ----------------------------------------------------------------------------
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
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

-- ----------------------------------------------------------------------------
-- Query 10: Calculate total revenue generated.
-- Concepts: SUM(), COUNT() on realized successful payments
-- ----------------------------------------------------------------------------
SELECT
    COUNT(payment_id)   AS successful_transactions,
    SUM(payment_amount) AS total_realized_revenue
FROM payments
WHERE payment_status = 'SUCCESS';

-- ----------------------------------------------------------------------------
-- Query 11: Calculate monthly sales revenue.
-- Concepts: DATE_FORMAT(), YEAR(), MONTH(), SUM(), COUNT(), AVG(), GROUP BY
-- ----------------------------------------------------------------------------
SELECT
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    COUNT(o.order_id)                  AS total_orders,
    SUM(o.total_amount)                AS monthly_revenue,
    ROUND(AVG(o.total_amount), 2)      AS avg_order_value
FROM orders o
WHERE o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED')
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month ASC;

-- ----------------------------------------------------------------------------
-- Query 12: Find the highest-value order.
-- Concepts: INNER JOIN, ORDER BY DESC, LIMIT 1 (see 08_subqueries.sql for MAX() tie-safe version)
-- ----------------------------------------------------------------------------
SELECT
    o.order_id,
    c.full_name AS customer_name,
    o.order_date,
    o.total_amount,
    o.order_status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.total_amount DESC
LIMIT 1;

-- ----------------------------------------------------------------------------
-- Query 13: Find customers who have placed more than 2 orders.
-- Concepts: INNER JOIN, COUNT(), GROUP BY, HAVING
-- ----------------------------------------------------------------------------
SELECT
    c.customer_id,
    c.full_name,
    c.city,
    COUNT(o.order_id)   AS total_orders,
    SUM(o.total_amount) AS total_order_value
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name, c.city
HAVING COUNT(o.order_id) > 2
ORDER BY total_orders DESC, total_order_value DESC;

-- ----------------------------------------------------------------------------
-- Query 14: Calculate total spending by each customer.
-- Concepts: LEFT JOIN, conditional SUM(CASE ...), COALESCE, GROUP BY
-- Note: Includes customers with ₹0.00 spending; excludes CANCELLED/unpaid PENDING orders.
-- ----------------------------------------------------------------------------
SELECT
    c.customer_id,
    c.full_name,
    c.city,
    COUNT(CASE WHEN o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED') THEN o.order_id END) AS valid_orders,
    COALESCE(SUM(CASE WHEN o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED') THEN o.total_amount END), 0.00) AS total_spent
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name, c.city
ORDER BY total_spent DESC, c.customer_id ASC;

-- ----------------------------------------------------------------------------
-- Query 15: Find the most popular product category (by units sold).
-- Concepts: Multi-table INNER JOIN, SUM(), COUNT(DISTINCT), GROUP BY, ORDER BY, LIMIT
-- ----------------------------------------------------------------------------
SELECT
    c.category_id,
    c.category_name,
    SUM(oi.quantity)            AS total_units_sold,
    COUNT(DISTINCT oi.order_id) AS orders_containing_category,
    SUM(oi.subtotal)            AS total_category_sales
FROM categories c
INNER JOIN products p     ON c.category_id = p.category_id
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o       ON oi.order_id = o.order_id
WHERE o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED')
GROUP BY c.category_id, c.category_name
ORDER BY total_units_sold DESC, total_category_sales DESC
LIMIT 1;

-- ----------------------------------------------------------------------------
-- Query 19: Find customers who have spent more than ₹20,000.
-- Concepts: INNER JOIN, SUM(), GROUP BY, HAVING
-- ----------------------------------------------------------------------------
SELECT
    c.customer_id,
    c.full_name,
    c.email,
    COUNT(o.order_id)   AS order_count,
    SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED')
GROUP BY c.customer_id, c.full_name, c.email
HAVING SUM(o.total_amount) > 20000.00
ORDER BY total_spent DESC;

-- ----------------------------------------------------------------------------
-- Query 20: Calculate the average order value.
-- Concepts: AVG(), MIN(), MAX(), COUNT() across valid orders
-- ----------------------------------------------------------------------------
SELECT
    COUNT(order_id)              AS valid_order_count,
    MIN(total_amount)            AS min_order_value,
    MAX(total_amount)            AS max_order_value,
    ROUND(AVG(total_amount), 2)  AS average_order_value,
    SUM(total_amount)            AS total_valid_order_value
FROM orders
WHERE order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED');

-- ----------------------------------------------------------------------------
-- Query 21: Find the total quantity of products sold in each category.
-- Concepts: LEFT JOIN (preserves categories with 0 sales), COALESCE(), SUM(), GROUP BY
-- ----------------------------------------------------------------------------
SELECT
    c.category_id,
    c.category_name,
    COALESCE(SUM(CASE
        WHEN o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED') THEN oi.quantity
    END), 0) AS total_quantity_sold,
    COALESCE(SUM(CASE
        WHEN o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED') THEN oi.subtotal
    END), 0.00) AS total_sales_amount
FROM categories c
LEFT JOIN products p     ON c.category_id = p.category_id
LEFT JOIN order_items oi ON p.product_id = oi.product_id
LEFT JOIN orders o       ON oi.order_id = o.order_id
GROUP BY c.category_id, c.category_name
ORDER BY total_quantity_sold DESC, c.category_id ASC;

-- ----------------------------------------------------------------------------
-- Query 23: Find the customer who has spent the most money.
-- Concepts: INNER JOIN, SUM(), GROUP BY, ORDER BY DESC, LIMIT 1
-- ----------------------------------------------------------------------------
SELECT
    c.customer_id,
    c.full_name,
    c.city,
    COUNT(o.order_id)   AS total_valid_orders,
    SUM(o.total_amount) AS total_spent
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED')
GROUP BY c.customer_id, c.full_name, c.city
ORDER BY total_spent DESC
LIMIT 1;

-- ----------------------------------------------------------------------------
-- Additional Aggregate Summary: Product Price Statistics by Category
-- Demonstrates COUNT(), MIN(), MAX(), AVG(), SUM() together.
-- ----------------------------------------------------------------------------
SELECT
    c.category_name,
    COUNT(p.product_id)         AS product_count,
    MIN(p.price)                AS lowest_price,
    MAX(p.price)                AS highest_price,
    ROUND(AVG(p.price), 2)      AS average_price,
    SUM(p.stock_quantity)       AS total_inventory_units
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name
ORDER BY average_price DESC;
