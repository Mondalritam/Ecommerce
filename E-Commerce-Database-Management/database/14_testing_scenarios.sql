-- ============================================================================
-- File: 14_testing_scenarios.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Executable test suite covering all 15 validation, constraint,
--          transaction, stored procedure, and integrity scenarios.
-- Note:    Negative test cases (expected to fail) are clearly marked. Run them
--          individually in MySQL Workbench to observe the exact MySQL error,
--          or leave commented out when running the script top-to-bottom.
-- ============================================================================

USE ecommerce_management;

-- ============================================================================
-- TEST 1: Insert a valid customer
-- Expected Output: 1 row affected; new customer assigned customer_id = LAST_INSERT_ID().
-- ============================================================================
INSERT INTO customers (full_name, email, phone, address, city, account_status)
VALUES ('Test Customer One', 'test.customer1@email.com', '9900011122', '10 Test Street', 'Pune', 'ACTIVE');

SET @test_cust_id = LAST_INSERT_ID();
SELECT customer_id, full_name, email, account_status FROM customers WHERE customer_id = @test_cust_id;

-- ============================================================================
-- TEST 2: Attempt to insert a duplicate customer email (NEGATIVE TEST)
-- Expected Error: Error Code 1062 - Duplicate entry 'test.customer1@email.com'
--                 for key 'customers.uq_customers_email'
-- ============================================================================
-- INSERT INTO customers (full_name, email, phone, city)
-- VALUES ('Duplicate Email User', 'test.customer1@email.com', '9900099999', 'Delhi');

-- ============================================================================
-- TEST 3: Insert a valid product
-- Expected Output: 1 row affected; new product assigned product_id = LAST_INSERT_ID().
-- ============================================================================
INSERT INTO products (product_name, category_id, description, price, stock_quantity, product_status)
VALUES ('Test USB-C Fast Charger', 6, '65W GaN charger for testing', 1999.00, 10, 'AVAILABLE');

SET @test_prod_id = LAST_INSERT_ID();
SELECT product_id, product_name, price, stock_quantity, product_status
FROM products WHERE product_id = @test_prod_id;

-- ============================================================================
-- TEST 4: Attempt to insert a product with a negative price (NEGATIVE TEST)
-- Expected Error: Error Code 3819 - Check constraint 'chk_products_price' is violated.
-- ============================================================================
-- INSERT INTO products (product_name, category_id, price, stock_quantity)
-- VALUES ('Invalid Negative Price Item', 6, -499.00, 5);

-- ============================================================================
-- TEST 5: Place an order successfully via PlaceOrder() stored procedure
-- Expected Output: Returns created_order_id, total_amount = 24999.00,
--                  and 'Order placed successfully'.
-- ============================================================================
SELECT product_id, product_name, stock_quantity AS stock_before_order
FROM products WHERE product_id = 2;

CALL PlaceOrder(1, 2, 1);

-- Capture the newly created order_id for Test 7, 8, 9
SET @placed_order_id = (SELECT MAX(order_id) FROM orders WHERE customer_id = 1);
SELECT * FROM orders WHERE order_id = @placed_order_id;
SELECT * FROM order_items WHERE order_id = @placed_order_id;
SELECT * FROM payments WHERE order_id = @placed_order_id;

-- ============================================================================
-- TEST 6: Attempt to order more products than available stock (NEGATIVE TEST)
-- Product 3 (Sony WH-1000XM5 Headphones) has stock_quantity = 3.
-- Expected Error: Error Code 1644 (SQLSTATE '45000') -
--                 'Order rejected: insufficient product stock.'
-- ============================================================================
-- CALL PlaceOrder(1, 3, 50);

-- ============================================================================
-- TEST 7: Verify inventory after successful ordering
-- Expected Output: Product 2 stock_quantity decreased by 1 (18 -> 17).
-- ============================================================================
SELECT product_id, product_name, stock_quantity AS stock_after_order
FROM products WHERE product_id = 2;

-- ============================================================================
-- TEST 8: Verify that inventory is restored after cancellation
-- Expected Output: Order status becomes 'CANCELLED', payment becomes 'REFUNDED',
--                  and Product 2 stock_quantity returns to 18.
-- ============================================================================
CALL CancelOrder(@placed_order_id);

SELECT order_id, order_status FROM orders WHERE order_id = @placed_order_id;
SELECT payment_id, order_id, payment_status FROM payments WHERE order_id = @placed_order_id;
SELECT product_id, product_name, stock_quantity AS stock_after_cancel
FROM products WHERE product_id = 2;

-- ============================================================================
-- TEST 9: Attempt to cancel an already cancelled order (NEGATIVE TEST)
-- Expected Error: Error Code 1644 (SQLSTATE '45000') -
--                 'Order is already CANCELLED. Cannot restore inventory twice.'
-- ============================================================================
-- CALL CancelOrder(@placed_order_id);

-- ============================================================================
-- TEST 10: Find customers who have never placed orders
-- Expected Output: Customers 14 (Pooja), 15 (Manish), 16 (Kavya), plus @test_cust_id.
-- ============================================================================
SELECT c.customer_id, c.full_name, c.email, c.account_status
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- ============================================================================
-- TEST 11: Find products that have never been purchased
-- Expected Output: Products 24, 25, 26, plus @test_prod_id.
-- ============================================================================
SELECT p.product_id, p.product_name, p.product_status
FROM products p
LEFT JOIN order_items oi ON p.product_id = oi.product_id
WHERE oi.order_item_id IS NULL
ORDER BY p.product_id;

-- ============================================================================
-- TEST 12: Verify total order calculations (Data Integrity Audit)
-- Expected Output: 0 mismatched rows (every order's total_amount == SUM(subtotal)).
-- ============================================================================
SELECT
    o.order_id,
    o.total_amount AS recorded_total,
    COALESCE(SUM(oi.subtotal), 0.00) AS calculated_subtotal_sum,
    (o.total_amount - COALESCE(SUM(oi.subtotal), 0.00)) AS discrepancy
FROM orders o
LEFT JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.total_amount
HAVING ABS(discrepancy) > 0.00;

-- ============================================================================
-- TEST 13: Test payment status updates
-- Demonstrates updating a PENDING COD payment to SUCCESS upon delivery, then restoring.
-- ============================================================================
SELECT payment_id, order_id, payment_method, payment_status
FROM payments WHERE order_id = 18;

UPDATE payments
SET payment_status = 'SUCCESS'
WHERE order_id = 18 AND payment_method = 'CASH_ON_DELIVERY';

SELECT payment_id, order_id, payment_method, payment_status
FROM payments WHERE order_id = 18;

-- Restore back to PENDING for sample data consistency
UPDATE payments
SET payment_status = 'PENDING'
WHERE order_id = 18 AND payment_method = 'CASH_ON_DELIVERY';

-- ============================================================================
-- TEST 14: Test foreign key restrictions (NEGATIVE TEST)
-- Expected Error: Error Code 1451 - Cannot delete or update a parent row:
--                 a foreign key constraint fails.
-- ============================================================================
-- DELETE FROM customers WHERE customer_id = 1;  -- Blocked by fk_orders_customer
-- DELETE FROM products  WHERE product_id = 1;   -- Blocked by fk_order_items_product
-- DELETE FROM categories WHERE category_id = 1; -- Blocked by fk_products_category

-- ============================================================================
-- TEST 15: Test transaction rollback after an unsuccessful order
-- Expected Output: Order is inserted inside transaction, ROLLBACK executes,
--                  and zero rows persist in orders or order_items.
-- ============================================================================
START TRANSACTION;

INSERT INTO orders (customer_id, order_date, total_amount, order_status)
VALUES (@test_cust_id, NOW(), 1999.00, 'PENDING');

SET @rb_order_id = LAST_INSERT_ID();

INSERT INTO order_items (order_id, product_id, quantity, unit_price, subtotal)
VALUES (@rb_order_id, @test_prod_id, 1, 1999.00, 1999.00);

-- Simulate failure before commit (e.g., payment gateway timeout)
ROLLBACK;

-- Confirm 0 rows remain for @rb_order_id
SELECT COUNT(*) AS persisted_rows_after_rollback
FROM orders WHERE order_id = @rb_order_id;

-- ============================================================================
-- CLEANUP TEST ARTIFACTS (Restores database to exact seeded state)
-- ============================================================================
DELETE FROM payments WHERE order_id = @placed_order_id;
DELETE FROM orders   WHERE order_id = @placed_order_id;
DELETE FROM products WHERE product_id = @test_prod_id;
DELETE FROM customers WHERE customer_id = @test_cust_id;
