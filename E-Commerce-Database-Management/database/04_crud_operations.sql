-- ============================================================================
-- File: 04_crud_operations.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Demonstrates full CRUD operations (CREATE, INSERT, SELECT, UPDATE,
--          DELETE) plus ALTER, DROP, and Foreign Key deletion behavior.
-- Note:    Demo inserts/updates/deletes clean up after themselves so the core
--          sample dataset remains intact for subsequent query scripts.
-- ============================================================================

USE ecommerce_management;

-- ============================================================================
-- 1. DDL OPERATIONS: CREATE, ALTER, DROP
-- ============================================================================

-- CREATE: Create a temporary promotional log table to demonstrate DDL
CREATE TABLE IF NOT EXISTS promo_campaigns (
    campaign_id   INT AUTO_INCREMENT PRIMARY KEY,
    campaign_name VARCHAR(100) NOT NULL,
    discount_pct  DECIMAL(5, 2) NOT NULL CHECK (discount_pct > 0 AND discount_pct <= 90)
) ENGINE=InnoDB;

-- ALTER: Add a new column to promo_campaigns and modify its size
ALTER TABLE promo_campaigns
    ADD COLUMN start_date DATE DEFAULT (CURRENT_DATE),
    MODIFY COLUMN campaign_name VARCHAR(150) NOT NULL;

-- ALTER on existing table: temporarily add loyalty_points to customers, then drop it
ALTER TABLE customers
    ADD COLUMN loyalty_points INT NOT NULL DEFAULT 0 CHECK (loyalty_points >= 0);

DESCRIBE customers;

ALTER TABLE customers
    DROP COLUMN loyalty_points;

-- DROP: Remove the temporary promo_campaigns table
DROP TABLE IF EXISTS promo_campaigns;

-- ============================================================================
-- 2. INSERT OPERATIONS (Adding New Records)
-- ============================================================================

-- Insert a new demo customer
INSERT INTO customers (full_name, email, phone, address, city, account_status)
VALUES ('Suresh Menon', 'suresh.menon@email.com', '9811122233', '24 MG Road, Camp', 'Pune', 'ACTIVE');

-- Insert a new demo product into Electronics (category_id = 1)
INSERT INTO products (product_name, category_id, description, price, stock_quantity, product_status)
VALUES ('boAt Stone 1200 Bluetooth Speaker', 1, '14W portable wireless speaker with RGB LEDs', 3499.00, 15, 'AVAILABLE');

-- ============================================================================
-- 3. SELECT OPERATIONS (Reading Records)
-- ============================================================================

-- 3a. Display all customers
SELECT customer_id, full_name, email, city, account_status, registration_date
FROM customers
ORDER BY customer_id;

-- 3b. Display all products
SELECT product_id, product_name, category_id, price, stock_quantity, product_status
FROM products
ORDER BY product_id;

-- 3c. Find products by category (Electronics)
SELECT p.product_id, p.product_name, c.category_name, p.price, p.stock_quantity
FROM products p
INNER JOIN categories c ON p.category_id = c.category_id
WHERE c.category_name = 'Electronics';

-- 3d. Display available products
SELECT product_id, product_name, price, stock_quantity
FROM products
WHERE product_status = 'AVAILABLE' AND stock_quantity > 0;

-- 3e. Find orders belonging to a particular customer (customer_id = 1)
SELECT order_id, order_date, total_amount, order_status
FROM orders
WHERE customer_id = 1
ORDER BY order_date DESC;

-- 3f. Display successful payments
SELECT payment_id, order_id, payment_date, payment_method, payment_amount, transaction_reference
FROM payments
WHERE payment_status = 'SUCCESS'
ORDER BY payment_date DESC;

-- ============================================================================
-- 4. UPDATE OPERATIONS (Modifying Existing Records)
-- ============================================================================

-- 4a. Update customer information (change phone & city for demo customer)
UPDATE customers
SET phone = '9899988877',
    city = 'Mumbai',
    account_status = 'INACTIVE'
WHERE email = 'suresh.menon@email.com';

-- 4b. Update product price and inventory for the demo product
UPDATE products
SET price = 3199.00,
    stock_quantity = stock_quantity + 5
WHERE product_name = 'boAt Stone 1200 Bluetooth Speaker';

-- 4c. Change order status and payment status (demonstration on Order 18, then restored)
-- Suppose Order 18 (COD) is delivered and COD cash is collected:
UPDATE orders
SET order_status = 'DELIVERED'
WHERE order_id = 18;

UPDATE payments
SET payment_status = 'SUCCESS'
WHERE order_id = 18 AND payment_method = 'CASH_ON_DELIVERY';

-- Verify updated Order 18 and its payment
SELECT o.order_id, o.order_status, p.payment_status
FROM orders o
JOIN payments p ON o.order_id = p.order_id
WHERE o.order_id = 18;

-- Restore Order 18 back to CONFIRMED / PENDING to keep core dataset consistent
UPDATE orders SET order_status = 'CONFIRMED' WHERE order_id = 18;
UPDATE payments SET payment_status = 'PENDING' WHERE order_id = 18 AND payment_method = 'CASH_ON_DELIVERY';

-- ============================================================================
-- 5. DELETE OPERATIONS & FOREIGN KEY RESTRICTIONS
-- ============================================================================

-- 5a. Safe deletion of a product WITHOUT order history
DELETE FROM products
WHERE product_name = 'boAt Stone 1200 Bluetooth Speaker'
  AND product_id NOT IN (SELECT DISTINCT product_id FROM order_items);

-- 5b. Safe deletion of an INACTIVE customer WITHOUT order history
DELETE FROM customers
WHERE email = 'suresh.menon@email.com'
  AND account_status = 'INACTIVE'
  AND customer_id NOT IN (SELECT DISTINCT customer_id FROM orders);

-- 5c. Foreign Key Restriction Explanation & Demonstration:
-- Attempting to delete a customer who HAS orders (e.g., customer_id = 13, Rahul Chatterjee)
-- or a product that HAS order_items (e.g., product_id = 1, Lenovo Laptop) will FAIL
-- with MySQL Error 1451: "Cannot delete or update a parent row: a foreign key constraint fails".
--
-- Uncomment to observe Error 1451:
-- DELETE FROM customers WHERE customer_id = 13;
-- DELETE FROM products  WHERE product_id = 1;
--
-- Why?
-- * ON DELETE RESTRICT (used on orders.customer_id, order_items.product_id,
--   products.category_id, payments.order_id):
--   Protects historical financial and order records from accidental deletion.
--   Instead of deleting customers or products with history, we mark them
--   account_status = 'INACTIVE' or product_status = 'DISCONTINUED'.
--
-- * ON DELETE CASCADE (used on order_items.order_id):
--   Order line items cannot exist without a parent order. If a draft/invalid
--   order row is deleted, its child order_items rows are automatically removed.
