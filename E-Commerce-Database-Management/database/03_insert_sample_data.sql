-- ============================================================================
-- File: 03_insert_sample_data.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Populates all 6 tables with realistic sample data:
--          - 16 Customers (includes ACTIVE/INACTIVE & customers without orders)
--          - 6 Categories
--          - 26 Products (includes low-stock items, out-of-stock, & unpurchased items)
--          - 22 Orders (spans Jan-Jun 2026 across all 5 order statuses)
--          - 42 Order Items (multi-product orders, preserved unit_price)
--          - 22 Payments (SUCCESS, FAILED, PENDING, REFUNDED across 5 methods)
-- ============================================================================

USE ecommerce_management;

-- Clear existing data in child-to-parent order for clean re-runs
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE payments;
TRUNCATE TABLE order_items;
TRUNCATE TABLE orders;
TRUNCATE TABLE products;
TRUNCATE TABLE categories;
TRUNCATE TABLE customers;
SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- 1. INSERT CUSTOMERS (16 records)
-- Customers 14, 15, 16 have never placed an order.
-- Customer 13 is INACTIVE with order history; Customer 15 is INACTIVE without orders.
-- ----------------------------------------------------------------------------
INSERT INTO customers (customer_id, full_name, email, phone, address, city, registration_date, account_status) VALUES
(1,  'Aarav Sharma',     'aarav.sharma@email.com',     '9876543210', '42 MG Road, Indiranagar',          'Bengaluru', '2025-10-05', 'ACTIVE'),
(2,  'Priya Nair',       'priya.nair@email.com',       '9876543211', '18 Marine Drive, Ernakulam',       'Kochi',     '2025-10-12', 'ACTIVE'),
(3,  'Rohan Verma',      'rohan.verma@email.com',      '9876543212', '704 Linking Road, Bandra West',    'Mumbai',    '2025-11-01', 'ACTIVE'),
(4,  'Sneha Iyer',       'sneha.iyer@email.com',       '9876543213', '15 Cathedral Road, Gopalapuram',   'Chennai',   '2025-11-18', 'ACTIVE'),
(5,  'Vikram Patel',     'vikram.patel@email.com',     '9876543214', '29 CG Road, Navrangpura',          'Ahmedabad', '2025-11-25', 'ACTIVE'),
(6,  'Ananya Reddy',     'ananya.reddy@email.com',     '9876543215', '102 Jubilee Hills Road No. 36',    'Hyderabad', '2025-12-03', 'ACTIVE'),
(7,  'Karthik Rao',      'karthik.rao@email.com',      '9876543216', '88 12th Main, Koramangala',        'Bengaluru', '2025-12-14', 'ACTIVE'),
(8,  'Meera Joshi',      'meera.joshi@email.com',      '9876543217', '54 FC Road, Shivajinagar',         'Pune',      '2025-12-28', 'ACTIVE'),
(9,  'Arjun Deshmukh',   'arjun.deshmukh@email.com',   '9876543218', '210 Koregaon Park Lane 7',         'Pune',      '2026-01-09', 'ACTIVE'),
(10, 'Divya Menon',      'divya.menon@email.com',      '9876543219', '9 Besant Nagar 4th Avenue',        'Chennai',   '2026-01-19', 'ACTIVE'),
(11, 'Siddharth Gupta',  'siddharth.gupta@email.com',  '9876543220', '33 Connaught Place, Block B',      'Delhi',     '2026-02-02', 'ACTIVE'),
(12, 'Neha Kulkarni',    'neha.kulkarni@email.com',    '9876543221', '12 Hiranandani Gardens, Powai',    'Mumbai',    '2026-02-15', 'ACTIVE'),
(13, 'Rahul Chatterjee', 'rahul.chatterjee@email.com', '9876543222', '77 Park Street, Ballygunge',       'Kolkata',   '2026-03-04', 'INACTIVE'),
(14, 'Pooja Singh',      'pooja.singh@email.com',      '9876543223', '5 MI Road, Panch Batti',           'Jaipur',    '2026-03-20', 'ACTIVE'),
(15, 'Manish Tiwari',    'manish.tiwari@email.com',    '9876543224', '64 Saket District Centre',         'Delhi',     '2026-04-10', 'INACTIVE'),
(16, 'Kavya Krishnan',   'kavya.krishnan@email.com',   '9876543225', '19 Whitefield Main Road',          'Bengaluru', '2026-05-05', 'ACTIVE');

-- ----------------------------------------------------------------------------
-- 2. INSERT CATEGORIES (6 records)
-- ----------------------------------------------------------------------------
INSERT INTO categories (category_id, category_name, description) VALUES
(1, 'Electronics',     'Laptops, smartphones, tablets, audio devices, and smart TVs'),
(2, 'Clothing',        'Men and women apparel, casual wear, formal shirts, and ethnic wear'),
(3, 'Books',           'Technical software engineering books, business, and self-help titles'),
(4, 'Home Appliances', 'Kitchen appliances, air purifiers, coffee makers, and vacuum cleaners'),
(5, 'Sports',          'Fitness equipment, badminton gear, footballs, and yoga accessories'),
(6, 'Accessories',     'Backpacks, watch straps, cables, and laptop hubs');

-- ----------------------------------------------------------------------------
-- 3. INSERT PRODUCTS (26 records)
-- Products 24, 25, 26 have never been purchased.
-- Products 3, 6, 10, 11, 17, 19, 22, 26 have stock_quantity < 5.
-- ----------------------------------------------------------------------------
INSERT INTO products (product_id, product_name, category_id, description, price, stock_quantity, created_at, product_status) VALUES
(1,  'Lenovo IdeaPad Slim 5 Laptop',           1, '14-inch FHD IPS, Ryzen 7, 16GB RAM, 512GB SSD',          58999.00, 12, '2025-11-01', 'AVAILABLE'),
(2,  'Samsung Galaxy A55 Smartphone',          1, '5G smartphone, 8GB RAM, 128GB storage, AMOLED display',    24999.00, 18, '2025-11-05', 'AVAILABLE'),
(3,  'Sony WH-1000XM5 Headphones',             1, 'Wireless noise-cancelling over-ear headphones',            22999.00,  3, '2025-11-10', 'AVAILABLE'),
(4,  'Apple iPad 10th Gen Tablet',             1, '10.9-inch Liquid Retina display, 64GB Wi-Fi',             34900.00,  9, '2025-11-12', 'AVAILABLE'),
(5,  'Logitech MX Master 3S Mouse',            1, 'Ergonomic wireless performance mouse with USB-C',           8995.00, 25, '2025-11-15', 'AVAILABLE'),
(6,  'LG 43-inch 4K Smart TV',                 1, '4K UHD LED Smart WebOS TV with HDR10',                     32990.00,  4, '2025-11-20', 'AVAILABLE'),
(7,  'Levis 511 Slim Fit Jeans',               2, 'Stretchable dark indigo denim jeans',                       2799.00, 40, '2025-11-22', 'AVAILABLE'),
(8,  'Allen Solly Formal Cotton Shirt',        2, '100% cotton regular-fit light blue formal shirt',           1899.00, 35, '2025-11-25', 'AVAILABLE'),
(9,  'Nike Dri-FIT Running T-Shirt',           2, 'Breathable moisture-wicking sports tee',                    1599.00, 28, '2025-12-01', 'AVAILABLE'),
(10, 'Woodland Leather Casual Jacket',         2, 'Genuine leather winter jacket with zip pockets',            6499.00,  2, '2025-12-04', 'AVAILABLE'),
(11, 'Fabindia Cotton Kurta Set',              2, 'Handloom cotton kurta with pajama',                         2499.00,  0, '2025-12-08', 'OUT_OF_STOCK'),
(12, 'Designing Data-Intensive Applications',  3, 'By Martin Kleppmann - distributed systems classic',         1499.00, 22, '2025-12-10', 'AVAILABLE'),
(13, 'SQL Performance Explained',              3, 'By Markus Winand - indexing and query tuning guide',        1199.00, 15, '2025-12-12', 'AVAILABLE'),
(14, 'Clean Code by Robert C. Martin',         3, 'A handbook of agile software craftsmanship',                 899.00, 30, '2025-12-15', 'AVAILABLE'),
(15, 'Atomic Habits by James Clear',           3, 'Practical framework for building good habits',               549.00, 50, '2025-12-18', 'AVAILABLE'),
(16, 'Philips Air Purifier AC1215',            4, 'HEPA filter room air purifier up to 333 sq ft',            11999.00,  8, '2025-12-20', 'AVAILABLE'),
(17, 'Morphy Richards Espresso Maker',         4, '15-bar pump espresso and cappuccino coffee machine',       14500.00,  3, '2025-12-22', 'AVAILABLE'),
(18, 'Bajaj Majesty 1600W Induction',          4, 'Touch-control induction cooktop with preset menus',         3299.00, 20, '2025-12-25', 'AVAILABLE'),
(19, 'Dyson V8 Cordless Vacuum',               4, 'Lightweight cordless stick vacuum cleaner',                29900.00,  4, '2026-01-02', 'AVAILABLE'),
(20, 'Yonex Astrox Badminton Racket',          5, 'Graphite head-heavy frame badminton racquet',               4599.00, 16, '2026-01-05', 'AVAILABLE'),
(21, 'Cosco Pro Football Size 5',              5, 'Hand-stitched waterproof PU match football',                899.00, 45, '2026-01-08', 'AVAILABLE'),
(22, 'PowerMax Motorized Treadmill',           5, '2.0 HP foldable home treadmill with LED display',          28999.00,  2, '2026-01-10', 'AVAILABLE'),
(23, 'Boldfit 6mm TPE Yoga Mat',               5, 'Anti-slip dual-layer exercise mat with carry strap',         799.00, 35, '2026-01-12', 'AVAILABLE'),
(24, 'Fossil Gen 6 Leather Strap',             6, '22mm quick-release genuine brown leather watch strap',      2299.00, 14, '2026-01-15', 'AVAILABLE'),
(25, 'Wildcraft 35L Laptop Backpack',          6, 'Water-resistant travel and office backpack',                1999.00, 19, '2026-01-18', 'AVAILABLE'),
(26, 'Belkin USB-C 7-in-1 Hub',                6, 'HDMI, SD card, and 100W PD multiport adapter',              4499.00,  0, '2026-01-20', 'DISCONTINUED');

-- ----------------------------------------------------------------------------
-- 4. INSERT ORDERS (22 records across Jan 2026 - Jun 2026)
-- ----------------------------------------------------------------------------
INSERT INTO orders (order_id, customer_id, order_date, total_amount, order_status) VALUES
(1,  1,  '2026-01-10 11:15:00', 67994.00, 'DELIVERED'),
(2,  2,  '2026-01-18 14:30:00',  3796.00, 'DELIVERED'),
(3,  3,  '2026-01-25 18:05:00', 30597.00, 'DELIVERED'),
(4,  13, '2026-02-03 10:20:00',  1698.00, 'DELIVERED'),
(5,  4,  '2026-02-11 16:45:00', 15298.00, 'DELIVERED'),
(6,  1,  '2026-02-19 12:10:00', 26197.00, 'DELIVERED'),
(7,  5,  '2026-02-26 20:00:00', 28999.00, 'CANCELLED'),
(8,  6,  '2026-03-05 09:40:00', 35449.00, 'DELIVERED'),
(9,  2,  '2026-03-14 15:25:00',  6297.00, 'DELIVERED'),
(10, 7,  '2026-03-22 19:50:00', 32990.00, 'PENDING'),
(11, 3,  '2026-04-02 11:30:00', 11098.00, 'DELIVERED'),
(12, 8,  '2026-04-10 13:15:00', 15049.00, 'DELIVERED'),
(13, 1,  '2026-04-18 17:05:00',  4796.00, 'DELIVERED'),
(14, 9,  '2026-04-27 10:45:00', 29900.00, 'SHIPPED'),
(15, 10, '2026-05-04 12:00:00', 19189.00, 'DELIVERED'),
(16, 2,  '2026-05-12 16:20:00', 13597.00, 'DELIVERED'),
(17, 11, '2026-05-20 21:10:00', 25898.00, 'PENDING'),
(18, 3,  '2026-05-28 14:00:00',  7898.00, 'CONFIRMED'),
(19, 12, '2026-06-03 11:40:00',  6297.00, 'SHIPPED'),
(20, 1,  '2026-06-08 15:55:00',  2546.00, 'CONFIRMED'),
(21, 6,  '2026-06-15 18:30:00', 22999.00, 'CANCELLED'),
(22, 4,  '2026-06-20 10:15:00', 60498.00, 'CONFIRMED');

-- ----------------------------------------------------------------------------
-- 5. INSERT ORDER_ITEMS (42 records)
-- ----------------------------------------------------------------------------
INSERT INTO order_items (order_id, product_id, quantity, unit_price, subtotal) VALUES
-- Order 1 (67994.00)
(1,  1,  1, 58999.00, 58999.00),
(1,  5,  1,  8995.00,  8995.00),
-- Order 2 (3796.00)
(2,  12, 1,  1499.00,  1499.00),
(2,  13, 1,  1199.00,  1199.00),
(2,  15, 2,   549.00,  1098.00),
-- Order 3 (30597.00)
(3,  2,  1, 24999.00, 24999.00),
(3,  7,  2,  2799.00,  5598.00),
-- Order 4 (1698.00)
(4,  14, 1,   899.00,   899.00),
(4,  23, 1,   799.00,   799.00),
-- Order 5 (15298.00)
(5,  16, 1, 11999.00, 11999.00),
(5,  18, 1,  3299.00,  3299.00),
-- Order 6 (26197.00)
(6,  3,  1, 22999.00, 22999.00),
(6,  9,  2,  1599.00,  3198.00),
-- Order 7 (28999.00 - CANCELLED)
(7,  22, 1, 28999.00, 28999.00),
-- Order 8 (35449.00)
(8,  4,  1, 34900.00, 34900.00),
(8,  15, 1,   549.00,   549.00),
-- Order 9 (6297.00)
(9,  8,  2,  1899.00,  3798.00),
(9,  11, 1,  2499.00,  2499.00),
-- Order 10 (32990.00 - PENDING / FAILED payment)
(10, 6,  1, 32990.00, 32990.00),
-- Order 11 (11098.00)
(11, 10, 1,  6499.00,  6499.00),
(11, 20, 1,  4599.00,  4599.00),
-- Order 12 (15049.00)
(12, 17, 1, 14500.00, 14500.00),
(12, 15, 1,   549.00,   549.00),
-- Order 13 (4796.00)
(13, 12, 2,  1499.00,  2998.00),
(13, 21, 2,   899.00,  1798.00),
-- Order 14 (29900.00)
(14, 19, 1, 29900.00, 29900.00),
-- Order 15 (19189.00)
(15, 5,  2,  8995.00, 17990.00),
(15, 13, 1,  1199.00,  1199.00),
-- Order 16 (13597.00)
(16, 16, 1, 11999.00, 11999.00),
(16, 23, 2,   799.00,  1598.00),
-- Order 17 (25898.00 - PENDING / FAILED payment)
(17, 2,  1, 24999.00, 24999.00),
(17, 14, 1,   899.00,   899.00),
-- Order 18 (7898.00 - CONFIRMED / COD PENDING)
(18, 18, 1,  3299.00,  3299.00),
(18, 20, 1,  4599.00,  4599.00),
-- Order 19 (6297.00)
(19, 7,  1,  2799.00,  2799.00),
(19, 8,  1,  1899.00,  1899.00),
(19, 9,  1,  1599.00,  1599.00),
-- Order 20 (2546.00)
(20, 15, 3,   549.00,  1647.00),
(20, 21, 1,   899.00,   899.00),
-- Order 21 (22999.00 - CANCELLED / FAILED payment)
(21, 3,  1, 22999.00, 22999.00),
-- Order 22 (60498.00)
(22, 1,  1, 58999.00, 58999.00),
(22, 12, 1,  1499.00,  1499.00);

-- ----------------------------------------------------------------------------
-- 6. INSERT PAYMENTS (22 records)
-- ----------------------------------------------------------------------------
INSERT INTO payments (order_id, payment_date, payment_method, payment_amount, payment_status, transaction_reference) VALUES
(1,  '2026-01-10 11:16:00', 'CREDIT_CARD',      67994.00, 'SUCCESS',  'TXN-20260110-0001'),
(2,  '2026-01-18 14:31:00', 'UPI',               3796.00, 'SUCCESS',  'TXN-20260118-0002'),
(3,  '2026-01-25 18:06:00', 'NET_BANKING',      30597.00, 'SUCCESS',  'TXN-20260125-0003'),
(4,  '2026-02-03 10:21:00', 'DEBIT_CARD',        1698.00, 'SUCCESS',  'TXN-20260203-0004'),
(5,  '2026-02-11 16:46:00', 'UPI',              15298.00, 'SUCCESS',  'TXN-20260211-0005'),
(6,  '2026-02-19 12:11:00', 'UPI',              26197.00, 'SUCCESS',  'TXN-20260219-0006'),
(7,  '2026-02-26 20:01:00', 'CREDIT_CARD',      28999.00, 'REFUNDED', 'TXN-20260226-0007'),
(8,  '2026-03-05 09:41:00', 'CREDIT_CARD',      35449.00, 'SUCCESS',  'TXN-20260305-0008'),
(9,  '2026-03-14 15:26:00', 'DEBIT_CARD',        6297.00, 'SUCCESS',  'TXN-20260314-0009'),
(10, '2026-03-22 19:51:00', 'NET_BANKING',      32990.00, 'FAILED',   'TXN-20260322-0010'),
(11, '2026-04-02 11:31:00', 'UPI',              11098.00, 'SUCCESS',  'TXN-20260402-0011'),
(12, '2026-04-10 13:16:00', 'CREDIT_CARD',      15049.00, 'SUCCESS',  'TXN-20260410-0012'),
(13, '2026-04-18 17:06:00', 'UPI',               4796.00, 'SUCCESS',  'TXN-20260418-0013'),
(14, '2026-04-27 10:46:00', 'CREDIT_CARD',      29900.00, 'SUCCESS',  'TXN-20260427-0014'),
(15, '2026-05-04 12:01:00', 'DEBIT_CARD',       19189.00, 'SUCCESS',  'TXN-20260504-0015'),
(16, '2026-05-12 16:21:00', 'UPI',              13597.00, 'SUCCESS',  'TXN-20260512-0016'),
(17, '2026-05-20 21:11:00', 'UPI',              25898.00, 'FAILED',   'TXN-20260520-0017'),
(18, '2026-05-28 14:01:00', 'CASH_ON_DELIVERY',  7898.00, 'PENDING',  'TXN-20260528-0018'),
(19, '2026-06-03 11:41:00', 'UPI',               6297.00, 'SUCCESS',  'TXN-20260603-0019'),
(20, '2026-06-08 15:56:00', 'DEBIT_CARD',        2546.00, 'SUCCESS',  'TXN-20260608-0020'),
(21, '2026-06-15 18:31:00', 'CREDIT_CARD',      22999.00, 'FAILED',   'TXN-20260615-0021'),
(22, '2026-06-20 10:16:00', 'NET_BANKING',      60498.00, 'SUCCESS',  'TXN-20260620-0022');

-- Quick row-count verification
SELECT 'customers'   AS table_name, COUNT(*) AS row_count FROM customers
UNION ALL
SELECT 'categories',  COUNT(*) FROM categories
UNION ALL
SELECT 'products',    COUNT(*) FROM products
UNION ALL
SELECT 'orders',      COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments',    COUNT(*) FROM payments;
