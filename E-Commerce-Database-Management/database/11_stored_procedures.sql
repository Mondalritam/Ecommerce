-- ============================================================================
-- File: 11_stored_procedures.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Defines reusable stored procedures for reporting and safe
--          transactional order processing & cancellation.
-- ============================================================================

USE ecommerce_management;

-- ============================================================================
-- How Stored Procedures Work & Differ From Normal SQL Queries:
-- - A normal SQL query is sent ad-hoc from the client each time.
-- - A stored procedure is a pre-compiled, named SQL program stored inside the
--   database schema. It supports input parameters, local variables, IF/ELSE
--   control flow, exception handlers (SQLEXCEPTION), and transactions.
-- - Benefits: Reduced network traffic, centralized business logic, stronger
--   data validation, and protection against SQL injection.
-- ============================================================================

DROP PROCEDURE IF EXISTS GetCustomerOrders;
DROP PROCEDURE IF EXISTS GetProductDetails;
DROP PROCEDURE IF EXISTS GetMonthlySales;
DROP PROCEDURE IF EXISTS GetTopSellingProducts;
DROP PROCEDURE IF EXISTS PlaceOrder;
DROP PROCEDURE IF EXISTS CancelOrder;

DELIMITER //

-- ----------------------------------------------------------------------------
-- 1. GetCustomerOrders(customer_id)
-- Returns order summary and payment status for a specific customer.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE GetCustomerOrders(IN p_customer_id INT)
BEGIN
    SELECT
        o.order_id,
        c.full_name AS customer_name,
        o.order_date,
        o.total_amount,
        o.order_status,
        COALESCE(pay.payment_method, 'NOT_INITIATED') AS payment_method,
        COALESCE(pay.payment_status, 'UNPAID')        AS payment_status
    FROM orders o
    INNER JOIN customers c ON o.customer_id = c.customer_id
    LEFT JOIN payments pay ON o.order_id = pay.order_id
    WHERE o.customer_id = p_customer_id
    ORDER BY o.order_date DESC;
END //

-- ----------------------------------------------------------------------------
-- 2. GetProductDetails(product_id)
-- Returns full product metadata, category, stock status, and historical units sold.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE GetProductDetails(IN p_product_id INT)
BEGIN
    SELECT
        p.product_id,
        p.product_name,
        c.category_name,
        p.description,
        p.price,
        p.stock_quantity,
        p.product_status,
        p.created_at,
        COALESCE(SUM(CASE
            WHEN o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED') THEN oi.quantity
        END), 0) AS total_units_sold
    FROM products p
    INNER JOIN categories c   ON p.category_id = c.category_id
    LEFT JOIN order_items oi  ON p.product_id = oi.product_id
    LEFT JOIN orders o        ON oi.order_id = o.order_id
    WHERE p.product_id = p_product_id
    GROUP BY
        p.product_id, p.product_name, c.category_name, p.description,
        p.price, p.stock_quantity, p.product_status, p.created_at;
END //

-- ----------------------------------------------------------------------------
-- 3. GetMonthlySales(year, month)
-- Returns order count, total revenue, and average order value for a given month.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE GetMonthlySales(IN p_year INT, IN p_month INT)
BEGIN
    SELECT
        p_year AS sales_year,
        p_month AS sales_month,
        COUNT(order_id) AS total_valid_orders,
        COALESCE(SUM(total_amount), 0.00) AS total_revenue,
        COALESCE(ROUND(AVG(total_amount), 2), 0.00) AS average_order_value
    FROM orders
    WHERE YEAR(order_date) = p_year
      AND MONTH(order_date) = p_month
      AND order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED');
END //

-- ----------------------------------------------------------------------------
-- 4. GetTopSellingProducts(limit)
-- Returns the top N best-selling products by units sold.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE GetTopSellingProducts(IN p_limit INT)
BEGIN
    DECLARE v_limit INT DEFAULT 5;
    IF p_limit IS NOT NULL AND p_limit > 0 THEN
        SET v_limit = p_limit;
    END IF;

    SELECT
        p.product_id,
        p.product_name,
        c.category_name,
        SUM(oi.quantity) AS total_units_sold,
        SUM(oi.subtotal) AS total_revenue
    FROM order_items oi
    INNER JOIN orders o     ON oi.order_id = o.order_id
    INNER JOIN products p   ON oi.product_id = p.product_id
    INNER JOIN categories c ON p.category_id = c.category_id
    WHERE o.order_status IN ('CONFIRMED', 'SHIPPED', 'DELIVERED')
    GROUP BY p.product_id, p.product_name, c.category_name
    ORDER BY total_units_sold DESC, total_revenue DESC
    LIMIT v_limit;
END //

-- ----------------------------------------------------------------------------
-- 5. PlaceOrder(customer_id, product_id, quantity)
-- Atomically validates customer & stock, creates order + order_item + payment,
-- calculates total, and deducts inventory inside an ACID transaction.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE PlaceOrder(
    IN p_customer_id INT,
    IN p_product_id  INT,
    IN p_quantity    INT
)
BEGIN
    DECLARE v_account_status VARCHAR(10) DEFAULT NULL;
    DECLARE v_price          DECIMAL(10, 2) DEFAULT NULL;
    DECLARE v_stock          INT DEFAULT NULL;
    DECLARE v_product_status VARCHAR(20) DEFAULT NULL;
    DECLARE v_order_id       INT;
    DECLARE v_subtotal       DECIMAL(12, 2);

    DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    -- Basic input validation
    IF p_quantity IS NULL OR p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order quantity must be greater than zero.';
    END IF;

    START TRANSACTION;

    -- 1. Verify customer exists and is ACTIVE
    SELECT account_status
    INTO v_account_status
    FROM customers
    WHERE customer_id = p_customer_id
    FOR SHARE;

    IF v_account_status IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid customer_id: customer does not exist.';
    END IF;

    IF v_account_status <> 'ACTIVE' THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order rejected: customer account is INACTIVE.';
    END IF;

    -- 2. Lock product row and verify availability and stock
    SELECT price, stock_quantity, product_status
    INTO v_price, v_stock, v_product_status
    FROM products
    WHERE product_id = p_product_id
    FOR UPDATE;

    IF v_price IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid product_id: product does not exist.';
    END IF;

    IF v_product_status <> 'AVAILABLE' THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order rejected: product is not AVAILABLE for purchase.';
    END IF;

    IF v_stock < p_quantity THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order rejected: insufficient product stock.';
    END IF;

    -- 3. Calculate order total using current product price
    SET v_subtotal = ROUND(v_price * p_quantity, 2);

    -- 4. Insert order record
    INSERT INTO orders (customer_id, order_date, total_amount, order_status)
    VALUES (p_customer_id, NOW(), v_subtotal, 'CONFIRMED');

    SET v_order_id = LAST_INSERT_ID();

    -- 5. Insert order item preserving unit_price at purchase time
    INSERT INTO order_items (order_id, product_id, quantity, unit_price, subtotal)
    VALUES (v_order_id, p_product_id, p_quantity, v_price, v_subtotal);

    -- 6. Deduct product inventory and auto-flag OUT_OF_STOCK if stock hits 0
    UPDATE products
    SET stock_quantity = stock_quantity - p_quantity,
        product_status = IF(stock_quantity - p_quantity = 0, 'OUT_OF_STOCK', product_status)
    WHERE product_id = p_product_id;

    -- 7. Record payment with guaranteed unique transaction reference
    INSERT INTO payments (order_id, payment_date, payment_method, payment_amount, payment_status, transaction_reference)
    VALUES (
        v_order_id,
        NOW(),
        'UPI',
        v_subtotal,
        'SUCCESS',
        CONCAT('TXN-SP-', v_order_id, '-', DATE_FORMAT(NOW(), '%Y%m%d%H%i%s'))
    );

    COMMIT;

    SELECT
        v_order_id AS created_order_id,
        p_customer_id AS customer_id,
        p_product_id AS product_id,
        p_quantity AS quantity,
        v_subtotal AS total_amount,
        'Order placed successfully' AS status_message;
END //

-- ----------------------------------------------------------------------------
-- 6. CancelOrder(order_id)
-- Safely cancels a non-delivered, non-cancelled order, restores stock once,
-- and refunds any successful payment.
-- ----------------------------------------------------------------------------
CREATE PROCEDURE CancelOrder(IN p_order_id INT)
BEGIN
    DECLARE v_order_status VARCHAR(20) DEFAULT NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND BEGIN END;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT order_status
    INTO v_order_status
    FROM orders
    WHERE order_id = p_order_id
    FOR UPDATE;

    IF v_order_status IS NULL THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order not found.';
    END IF;

    IF v_order_status = 'CANCELLED' THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Order is already CANCELLED. Cannot restore inventory twice.';
    END IF;

    IF v_order_status = 'DELIVERED' THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Delivered orders cannot be cancelled via CancelOrder.';
    END IF;

    -- Restore inventory for all order items
    UPDATE products p
    INNER JOIN order_items oi ON p.product_id = oi.product_id
    SET p.stock_quantity = p.stock_quantity + oi.quantity,
        p.product_status = IF(p.product_status = 'OUT_OF_STOCK', 'AVAILABLE', p.product_status)
    WHERE oi.order_id = p_order_id;

    -- Update order status
    UPDATE orders
    SET order_status = 'CANCELLED'
    WHERE order_id = p_order_id;

    -- Update payment status
    UPDATE payments
    SET payment_status = CASE
        WHEN payment_status = 'SUCCESS' THEN 'REFUNDED'
        WHEN payment_status = 'PENDING' THEN 'FAILED'
        ELSE payment_status
    END
    WHERE order_id = p_order_id;

    COMMIT;

    SELECT
        p_order_id AS cancelled_order_id,
        'Order cancelled and inventory restored successfully' AS status_message;
END //

DELIMITER ;

-- ----------------------------------------------------------------------------
-- Sample Procedure Calls
-- ----------------------------------------------------------------------------
CALL GetCustomerOrders(1);
CALL GetProductDetails(1);
CALL GetMonthlySales(2026, 1);
CALL GetTopSellingProducts(5);
