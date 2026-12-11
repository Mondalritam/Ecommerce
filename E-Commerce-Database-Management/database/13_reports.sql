-- ============================================================================
-- File: 13_reports.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Executive management reports combining views, CTEs, window
--          functions, and aggregations for business decision-making.
-- ============================================================================

USE ecommerce_management;

-- ----------------------------------------------------------------------------
-- Report 1: Executive Storefront KPI Dashboard
-- ----------------------------------------------------------------------------
SELECT
    (SELECT COUNT(*) FROM customers WHERE account_status = 'ACTIVE') AS active_customers,
    (SELECT COUNT(*) FROM products  WHERE product_status = 'AVAILABLE' AND stock_quantity > 0) AS active_skus,
    (SELECT COUNT(*) FROM orders    WHERE order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED')) AS valid_orders,
    (SELECT COUNT(*) FROM orders    WHERE order_status = 'CANCELLED') AS cancelled_orders,
    (SELECT COALESCE(SUM(payment_amount), 0.00) FROM payments WHERE payment_status = 'SUCCESS') AS realized_revenue,
    (SELECT COALESCE(ROUND(AVG(total_amount), 2), 0.00) FROM orders WHERE order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED')) AS avg_order_value;

-- ----------------------------------------------------------------------------
-- Report 2: Payment Method Performance & Success Rate Breakdown
-- ----------------------------------------------------------------------------
SELECT
    payment_method,
    COUNT(*) AS total_attempts,
    SUM(CASE WHEN payment_status = 'SUCCESS'  THEN 1 ELSE 0 END) AS success_count,
    SUM(CASE WHEN payment_status = 'FAILED'   THEN 1 ELSE 0 END) AS failed_count,
    SUM(CASE WHEN payment_status = 'PENDING'  THEN 1 ELSE 0 END) AS pending_count,
    SUM(CASE WHEN payment_status = 'REFUNDED' THEN 1 ELSE 0 END) AS refunded_count,
    COALESCE(SUM(CASE WHEN payment_status = 'SUCCESS' THEN payment_amount END), 0.00) AS collected_amount,
    ROUND(
        (SUM(CASE WHEN payment_status = 'SUCCESS' THEN 1 ELSE 0 END) / COUNT(*)) * 100,
        2
    ) AS success_rate_pct
FROM payments
GROUP BY payment_method
ORDER BY collected_amount DESC;

-- ----------------------------------------------------------------------------
-- Report 3: Inventory Valuation & Reorder Priority Report
-- ----------------------------------------------------------------------------
SELECT
    c.category_name,
    p.product_id,
    p.product_name,
    p.price,
    p.stock_quantity,
    ROUND(p.price * p.stock_quantity, 2) AS inventory_value,
    p.product_status,
    CASE
        WHEN p.product_status = 'DISCONTINUED' THEN 'DO NOT REORDER'
        WHEN p.stock_quantity = 0              THEN 'REORDER IMMEDIATELY'
        WHEN p.stock_quantity < 5              THEN 'LOW STOCK ALERT'
        ELSE 'HEALTHY'
    END AS stock_health
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
ORDER BY
    FIELD(stock_health, 'REORDER IMMEDIATELY', 'LOW STOCK ALERT', 'HEALTHY', 'DO NOT REORDER'),
    p.stock_quantity ASC;

-- ----------------------------------------------------------------------------
-- Report 4: Monthly Sales Trend with Month-over-Month Growth (LAG Window Function)
-- ----------------------------------------------------------------------------
WITH monthly_totals AS (
    SELECT
        sales_month,
        order_count,
        total_revenue
    FROM monthly_sales_view
)
SELECT
    sales_month,
    order_count,
    total_revenue,
    LAG(total_revenue) OVER (ORDER BY sales_month) AS prev_month_revenue,
    ROUND(
        total_revenue - LAG(total_revenue) OVER (ORDER BY sales_month),
        2
    ) AS mom_revenue_change
FROM monthly_totals
ORDER BY sales_month;

-- ----------------------------------------------------------------------------
-- Report 5: Customer Segmentation Report (VIP / Regular / Occasional / Dormant)
-- ----------------------------------------------------------------------------
SELECT
    customer_id,
    full_name,
    city,
    valid_orders,
    total_spent,
    CASE
        WHEN valid_orders = 0       THEN 'Dormant (No Valid Orders)'
        WHEN total_spent >= 40000   THEN 'VIP Customer'
        WHEN total_spent >= 15000   THEN 'High-Value Customer'
        ELSE 'Regular Customer'
    END AS customer_segment
FROM customer_order_summary_view
ORDER BY total_spent DESC, customer_id ASC;
