-- ============================================================================
-- File: 09_views.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Creates 5 reusable SQL Views to simplify reporting, abstract
--          multi-table joins, and provide clean access to common metrics.
-- ============================================================================

USE ecommerce_management;

-- ============================================================================
-- Why Use Views?
-- 1. Reusability: Encapsulate complex multi-table JOINs and aggregations once.
-- 2. Abstraction: Downstream analysts query a simple virtual table without
--    memorizing join keys or filter rules (e.g., excluding CANCELLED orders).
-- 3. Security: Expose only non-sensitive columns (e.g., hide addresses/phones).
-- 4. Consistency: Guarantees every report calculates revenue the same way.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- View 1: available_products_view
-- Shows only active, in-stock products with their category names.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW available_products_view AS
SELECT
    p.product_id,
    p.product_name,
    c.category_name,
    p.price,
    p.stock_quantity,
    p.created_at
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
WHERE p.product_status = 'AVAILABLE'
  AND p.stock_quantity > 0;

-- ----------------------------------------------------------------------------
-- View 2: customer_order_summary_view
-- Aggregates total orders, valid orders, total spending, and last order date
-- for every customer (including those with 0 orders).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW customer_order_summary_view AS
SELECT
    c.customer_id,
    c.full_name,
    c.email,
    c.city,
    c.account_status,
    COUNT(o.order_id) AS total_orders_placed,
    COUNT(CASE WHEN o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED') THEN o.order_id END) AS valid_orders,
    COALESCE(SUM(CASE WHEN o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED') THEN o.total_amount END), 0.00) AS total_spent,
    MAX(o.order_date) AS last_order_date
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.full_name, c.email, c.city, c.account_status;

-- ----------------------------------------------------------------------------
-- View 3: order_details_view
-- Flattened line-item view joining orders, customers, order_items, products,
-- categories, and payment status for quick order inspection.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW order_details_view AS
SELECT
    o.order_id,
    o.order_date,
    o.order_status,
    c.customer_id,
    c.full_name AS customer_name,
    c.city      AS customer_city,
    p.product_id,
    p.product_name,
    cat.category_name,
    oi.quantity,
    oi.unit_price,
    oi.subtotal,
    o.total_amount AS order_total,
    COALESCE(pay.payment_method, 'NOT_INITIATED') AS payment_method,
    COALESCE(pay.payment_status, 'UNPAID')        AS payment_status
FROM orders o
INNER JOIN customers c    ON o.customer_id = c.customer_id
INNER JOIN order_items oi ON o.order_id = oi.order_id
INNER JOIN products p     ON oi.product_id = p.product_id
INNER JOIN categories cat ON p.category_id = cat.category_id
LEFT JOIN payments pay    ON o.order_id = pay.order_id;

-- ----------------------------------------------------------------------------
-- View 4: successful_payments_view
-- Displays only completed/successful payment transactions with customer context.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW successful_payments_view AS
SELECT
    pay.payment_id,
    pay.order_id,
    c.customer_id,
    c.full_name AS customer_name,
    pay.payment_date,
    pay.payment_method,
    pay.payment_amount,
    pay.transaction_reference,
    o.order_status
FROM payments pay
INNER JOIN orders o    ON pay.order_id = o.order_id
INNER JOIN customers c ON o.customer_id = c.customer_id
WHERE pay.payment_status = 'SUCCESS';

-- ----------------------------------------------------------------------------
-- View 5: monthly_sales_view
-- Summarizes monthly order counts and revenue for valid orders.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW monthly_sales_view AS
SELECT
    YEAR(o.order_date)                 AS sales_year,
    MONTH(o.order_date)                AS sales_month_num,
    DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
    COUNT(o.order_id)                  AS order_count,
    SUM(o.total_amount)                AS total_revenue,
    ROUND(AVG(o.total_amount), 2)      AS avg_order_value
FROM orders o
WHERE o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED')
GROUP BY YEAR(o.order_date), MONTH(o.order_date), DATE_FORMAT(o.order_date, '%Y-%m');

-- ----------------------------------------------------------------------------
-- Verify views by querying each one
-- ----------------------------------------------------------------------------
SELECT * FROM available_products_view ORDER BY price DESC LIMIT 5;
SELECT * FROM customer_order_summary_view ORDER BY total_spent DESC LIMIT 5;
SELECT * FROM order_details_view WHERE order_id = 1;
SELECT * FROM successful_payments_view ORDER BY payment_date DESC LIMIT 5;
SELECT * FROM monthly_sales_view ORDER BY sales_month;
