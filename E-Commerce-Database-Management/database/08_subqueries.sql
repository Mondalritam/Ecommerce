-- ============================================================================
-- File: 08_subqueries.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Demonstrates single-row, multi-row (IN/NOT IN), correlated,
--          EXISTS/NOT EXISTS subqueries, CTEs (WITH), and Window Functions
--          (RANK, DENSE_RANK, ROW_NUMBER).
--          Includes Important Queries: #24 and #25.
-- ============================================================================

USE ecommerce_management;

-- ----------------------------------------------------------------------------
-- Query 24: Find products whose price is above their category's average price.
-- Concepts: Correlated Subquery with AVG()
-- How it works: For each product row `p1`, the inner query calculates AVG(price)
--               strictly for `p1.category_id`, then compares `p1.price > avg`.
-- ----------------------------------------------------------------------------
SELECT
    p1.product_id,
    p1.product_name,
    c.category_name,
    p1.price,
    ROUND((
        SELECT AVG(p2.price)
        FROM products p2
        WHERE p2.category_id = p1.category_id
    ), 2) AS category_avg_price
FROM products p1
INNER JOIN categories c ON p1.category_id = c.category_id
WHERE p1.price > (
    SELECT AVG(p2.price)
    FROM products p2
    WHERE p2.category_id = p1.category_id
)
ORDER BY c.category_name, p1.price DESC;

-- ----------------------------------------------------------------------------
-- Query 25: Calculate percentage contribution of each category to total sales.
-- Concepts: Common Table Expression (CTE), Window Function SUM() OVER(),
--           LEFT JOIN, ROUND()
-- ----------------------------------------------------------------------------
WITH category_sales AS (
    SELECT
        c.category_id,
        c.category_name,
        COALESCE(SUM(CASE
            WHEN o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED') THEN oi.subtotal
        END), 0.00) AS category_revenue
    FROM categories c
    LEFT JOIN products p     ON c.category_id = p.category_id
    LEFT JOIN order_items oi ON p.product_id = oi.product_id
    LEFT JOIN orders o       ON oi.order_id = o.order_id
    GROUP BY c.category_id, c.category_name
)
SELECT
    category_id,
    category_name,
    category_revenue,
    SUM(category_revenue) OVER () AS grand_total_sales,
    ROUND(
        (category_revenue / NULLIF(SUM(category_revenue) OVER (), 0)) * 100,
        2
    ) AS revenue_share_pct
FROM category_sales
ORDER BY category_revenue DESC, category_id ASC;

-- ----------------------------------------------------------------------------
-- Subquery Type 1: Single-Row Subquery (with Aggregate Function)
-- Find the order(s) matching the exact maximum order value (handles ties safely).
-- ----------------------------------------------------------------------------
SELECT
    o.order_id,
    c.full_name AS customer_name,
    o.order_date,
    o.total_amount,
    o.order_status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
WHERE o.total_amount = (
    SELECT MAX(total_amount)
    FROM orders
);

-- ----------------------------------------------------------------------------
-- Subquery Type 2: Multiple-Row Subquery using IN
-- Find all customers who have purchased at least one 'Electronics' product.
-- ----------------------------------------------------------------------------
SELECT
    customer_id,
    full_name,
    email,
    city
FROM customers
WHERE customer_id IN (
    SELECT DISTINCT o.customer_id
    FROM orders o
    INNER JOIN order_items oi ON o.order_id = oi.order_id
    INNER JOIN products p     ON oi.product_id = p.product_id
    INNER JOIN categories c   ON p.category_id = c.category_id
    WHERE c.category_name = 'Electronics'
      AND o.order_status <> 'CANCELLED'
)
ORDER BY customer_id;

-- ----------------------------------------------------------------------------
-- Subquery Type 3: Multiple-Row Subquery using NOT IN
-- Find products never ordered (IS NOT NULL prevents NULL trap in NOT IN).
-- ----------------------------------------------------------------------------
SELECT
    product_id,
    product_name,
    price,
    product_status
FROM products
WHERE product_id NOT IN (
    SELECT DISTINCT product_id
    FROM order_items
    WHERE product_id IS NOT NULL
)
ORDER BY product_id;

-- ----------------------------------------------------------------------------
-- Subquery Type 4: EXISTS and NOT EXISTS (Correlated Subqueries)
-- 4a. EXISTS: Customers with at least one successful payment
-- ----------------------------------------------------------------------------
SELECT
    c.customer_id,
    c.full_name,
    c.city
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders o
    INNER JOIN payments p ON o.order_id = p.order_id
    WHERE o.customer_id = c.customer_id
      AND p.payment_status = 'SUCCESS'
)
ORDER BY c.customer_id;

-- 4b. NOT EXISTS: Customers who have NEVER placed any order
SELECT
    c.customer_id,
    c.full_name,
    c.email,
    c.account_status
FROM customers c
WHERE NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.customer_id = c.customer_id
)
ORDER BY c.customer_id;

-- ----------------------------------------------------------------------------
-- Window Functions Demonstration: RANK(), DENSE_RANK(), ROW_NUMBER()
-- Rank customers by total spending and rank products by price within category.
-- ----------------------------------------------------------------------------

-- A. Rank customers by realized spending using CTE + Window Functions
WITH customer_spend AS (
    SELECT
        c.customer_id,
        c.full_name,
        c.city,
        COALESCE(SUM(CASE
            WHEN o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED') THEN o.total_amount
        END), 0.00) AS total_spent
    FROM customers c
    LEFT JOIN orders o ON c.customer_id = o.customer_id
    GROUP BY c.customer_id, c.full_name, c.city
)
SELECT
    customer_id,
    full_name,
    city,
    total_spent,
    ROW_NUMBER() OVER (ORDER BY total_spent DESC, customer_id ASC) AS row_num,
    RANK()       OVER (ORDER BY total_spent DESC) AS spend_rank,
    DENSE_RANK() OVER (ORDER BY total_spent DESC) AS dense_spend_rank
FROM customer_spend
ORDER BY total_spent DESC, customer_id ASC;

-- B. Partitioned Window Function: Top 2 most expensive products per category
WITH ranked_products AS (
    SELECT
        c.category_name,
        p.product_id,
        p.product_name,
        p.price,
        DENSE_RANK() OVER (
            PARTITION BY c.category_id
            ORDER BY p.price DESC
        ) AS price_rank_in_category
    FROM products p
    INNER JOIN categories c ON p.category_id = c.category_id
)
SELECT
    category_name,
    product_id,
    product_name,
    price,
    price_rank_in_category
FROM ranked_products
WHERE price_rank_in_category <= 2
ORDER BY category_name, price_rank_in_category;
