-- ============================================================================
-- File: 10_transactions.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Demonstrates ACID transactions using START TRANSACTION, COMMIT,
--          ROLLBACK, and SELECT ... FOR UPDATE for order placement and
--          order cancellation with safe inventory management.
-- ============================================================================

USE ecommerce_management;

-- ============================================================================
-- How Transactions Maintain Database Consistency (ACID):
-- - Atomicity:   All steps (create order, add items, deduct stock, log payment)
--                succeed together or roll back completely if any step fails.
-- - Consistency: CHECK constraints and totals remain valid (never negative stock).
-- - Isolation:   SELECT ... FOR UPDATE locks product/order rows to prevent
--                concurrent transactions from overselling the last unit.
-- - Durability:  Once COMMIT runs, changes persist permanently.
-- ============================================================================

-- ============================================================================
-- SCENARIO 1: Successful Multi-Product Order Placement (COMMIT)
-- Customer 6 (Ananya Reddy, ACTIVE) orders:
--   - 1x Product 5 (Logitech MX Master 3S Mouse @ 8995.00, stock 25 -> 24)
--   - 2x Product 14 (Clean Code Book @ 899.00, stock 30 -> 28)
-- Total = 8995.00 + 1798.00 = 10793.00
-- ============================================================================

-- Inspect stock BEFORE transaction
SELECT product_id, product_name, stock_quantity
FROM products
WHERE product_id IN (5, 14);

START TRANSACTION;

-- Step 1: Verify customer exists and is ACTIVE (shared lock)
SELECT customer_id, full_name, account_status
FROM customers
WHERE customer_id = 6 AND account_status = 'ACTIVE'
FOR SHARE;

-- Step 2: Lock and verify requested products exist and have sufficient stock
SELECT product_id, product_name, price, stock_quantity, product_status
FROM products
WHERE product_id IN (5, 14)
  AND product_status = 'AVAILABLE'
FOR UPDATE;

-- Step 3: Create the order header
INSERT INTO orders (customer_id, order_date, total_amount, order_status)
VALUES (6, NOW(), 0.00, 'PENDING');

SET @new_order_id = LAST_INSERT_ID();

-- Step 4: Insert order items using current unit_price from products table
INSERT INTO order_items (order_id, product_id, quantity, unit_price, subtotal)
SELECT @new_order_id, product_id, 1, price, ROUND(1 * price, 2)
FROM products
WHERE product_id = 5 AND stock_quantity >= 1;

INSERT INTO order_items (order_id, product_id, quantity, unit_price, subtotal)
SELECT @new_order_id, product_id, 2, price, ROUND(2 * price, 2)
FROM products
WHERE product_id = 14 AND stock_quantity >= 2;

-- Step 5: Calculate and update total_amount from order_items
UPDATE orders
SET total_amount = (
        SELECT COALESCE(SUM(subtotal), 0.00)
        FROM order_items
        WHERE order_id = @new_order_id
    ),
    order_status = 'CONFIRMED'
WHERE order_id = @new_order_id;

-- Step 6: Reduce product stock quantities (CHECK stock_quantity >= 0 prevents negative stock)
UPDATE products
SET stock_quantity = stock_quantity - 1
WHERE product_id = 5 AND stock_quantity >= 1;

UPDATE products
SET stock_quantity = stock_quantity - 2
WHERE product_id = 14 AND stock_quantity >= 2;

-- Step 7: Create associated payment record with unique transaction_reference
INSERT INTO payments (order_id, payment_date, payment_method, payment_amount, payment_status, transaction_reference)
SELECT
    order_id,
    NOW(),
    'UPI',
    total_amount,
    'SUCCESS',
    CONCAT('TXN-DEMO-', order_id)
FROM orders
WHERE order_id = @new_order_id;

COMMIT;

-- Verify committed order, items, payment, and reduced stock
SELECT * FROM orders WHERE order_id = @new_order_id;
SELECT * FROM order_items WHERE order_id = @new_order_id;
SELECT * FROM payments WHERE order_id = @new_order_id;
SELECT product_id, product_name, stock_quantity FROM products WHERE product_id IN (5, 14);

-- ============================================================================
-- SCENARIO 2: Order Cancellation Transaction (COMMIT)
-- Cancels @new_order_id created above, restores stock once, and marks payment REFUNDED.
-- Note: For full programmatic validation (preventing double cancellation),
--       see the CancelOrder() stored procedure in 11_stored_procedures.sql.
-- ============================================================================

START TRANSACTION;

-- Step 1: Lock the order row and verify it is eligible for cancellation
SELECT order_id, order_status
FROM orders
WHERE order_id = @new_order_id
FOR UPDATE;

-- Step 2: Restore inventory ONLY if order is not already CANCELLED or DELIVERED
UPDATE products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
INNER JOIN orders o       ON oi.order_id = o.order_id
SET p.stock_quantity = p.stock_quantity + oi.quantity,
    p.product_status = IF(p.product_status = 'OUT_OF_STOCK', 'AVAILABLE', p.product_status)
WHERE oi.order_id = @new_order_id
  AND o.order_status NOT IN ('CANCELLED', 'DELIVERED');

-- Step 3: Update order status to CANCELLED
UPDATE orders
SET order_status = 'CANCELLED'
WHERE order_id = @new_order_id
  AND order_status NOT IN ('CANCELLED', 'DELIVERED');

-- Step 4: Refund payment if it was SUCCESS
UPDATE payments
SET payment_status = 'REFUNDED'
WHERE order_id = @new_order_id
  AND payment_status = 'SUCCESS';

COMMIT;

-- Verify stock is restored to original values (25 and 30) and order/payment updated
SELECT product_id, product_name, stock_quantity FROM products WHERE product_id IN (5, 14);
SELECT order_id, order_status FROM orders WHERE order_id = @new_order_id;
SELECT payment_id, order_id, payment_status FROM payments WHERE order_id = @new_order_id;

-- ============================================================================
-- SCENARIO 3: Unsuccessful Order Transaction (ROLLBACK Demonstration)
-- Simulates an order creation that fails validation (e.g., insufficient stock)
-- and rolls back completely so no orphan order or partial stock deduction remains.
-- ============================================================================

START TRANSACTION;

INSERT INTO orders (customer_id, order_date, total_amount, order_status)
VALUES (2, NOW(), 22999.00, 'PENDING');

SET @failed_order_id = LAST_INSERT_ID();

INSERT INTO order_items (order_id, product_id, quantity, unit_price, subtotal)
VALUES (@failed_order_id, 3, 10, 22999.00, 229990.00);
-- Notice: Product 3 (Sony WH-1000XM5) only has 3 units in stock!
-- Because requested qty (10) > available stock (3), we abort and ROLLBACK.

ROLLBACK;

-- Verify @failed_order_id does NOT exist in orders or order_items
SELECT * FROM orders WHERE order_id = @failed_order_id;
SELECT product_id, product_name, stock_quantity FROM products WHERE product_id = 3;

-- Clean up the Scenario 1 demo order so the core 22-order sample dataset stays pristine
DELETE FROM payments WHERE order_id = @new_order_id;
DELETE FROM orders   WHERE order_id = @new_order_id;
