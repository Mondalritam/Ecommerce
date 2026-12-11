-- ============================================================================
-- File: 02_create_tables.sql
-- Project: E-Commerce Database Management System (MySQL 8.0+)
-- Purpose: Defines all 6 normalized relational tables (3NF) with primary keys,
--          foreign keys, unique constraints, defaults, and CHECK constraints.
-- ============================================================================

USE ecommerce_management;

-- Drop tables in reverse dependency order if re-running this script standalone
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

-- ----------------------------------------------------------------------------
-- 1. CUSTOMERS TABLE
-- Stores registered customer profiles and account statuses.
-- ----------------------------------------------------------------------------
CREATE TABLE customers (
    customer_id       INT AUTO_INCREMENT PRIMARY KEY,
    full_name         VARCHAR(100) NOT NULL,
    email             VARCHAR(150) NOT NULL,
    phone             VARCHAR(20),
    address           TEXT,
    city              VARCHAR(60),
    registration_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    account_status    VARCHAR(10) NOT NULL DEFAULT 'ACTIVE',

    CONSTRAINT uq_customers_email UNIQUE (email),
    CONSTRAINT chk_customers_name CHECK (CHAR_LENGTH(TRIM(full_name)) > 0),
    CONSTRAINT chk_customers_status CHECK (account_status IN ('ACTIVE', 'INACTIVE'))
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. CATEGORIES TABLE
-- Stores distinct product categories (eliminates category duplication in products).
-- ----------------------------------------------------------------------------
CREATE TABLE categories (
    category_id   INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(80) NOT NULL,
    description   TEXT,

    CONSTRAINT uq_categories_name UNIQUE (category_name)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. PRODUCTS TABLE
-- Stores product catalog, pricing, inventory levels, and availability status.
-- ----------------------------------------------------------------------------
CREATE TABLE products (
    product_id     INT AUTO_INCREMENT PRIMARY KEY,
    product_name   VARCHAR(150) NOT NULL,
    category_id    INT NOT NULL,
    description    TEXT,
    price          DECIMAL(10, 2) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0,
    created_at     DATE NOT NULL DEFAULT (CURRENT_DATE),
    product_status VARCHAR(20) NOT NULL DEFAULT 'AVAILABLE',

    CONSTRAINT chk_products_price CHECK (price > 0),
    CONSTRAINT chk_products_stock CHECK (stock_quantity >= 0),
    CONSTRAINT chk_products_status CHECK (product_status IN ('AVAILABLE', 'OUT_OF_STOCK', 'DISCONTINUED')),
    CONSTRAINT fk_products_category FOREIGN KEY (category_id)
        REFERENCES categories (category_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. ORDERS TABLE
-- Stores customer order headers (order timestamp, total value, lifecycle status).
-- ----------------------------------------------------------------------------
CREATE TABLE orders (
    order_id     INT AUTO_INCREMENT PRIMARY KEY,
    customer_id  INT NOT NULL,
    order_date   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(12, 2) NOT NULL DEFAULT 0.00,
    order_status VARCHAR(20) NOT NULL DEFAULT 'PENDING',

    CONSTRAINT chk_orders_total CHECK (total_amount >= 0),
    CONSTRAINT chk_orders_status CHECK (
        order_status IN ('PENDING', 'CONFIRMED', 'SHIPPED', 'DELIVERED', 'CANCELLED')
    ),
    CONSTRAINT fk_orders_customer FOREIGN KEY (customer_id)
        REFERENCES customers (customer_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. ORDER_ITEMS TABLE
-- Junction/bridge table resolving the M:N relationship between Orders and Products.
-- Preserves historical unit_price at purchase time.
-- ----------------------------------------------------------------------------
CREATE TABLE order_items (
    order_item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id      INT NOT NULL,
    product_id    INT NOT NULL,
    quantity      INT NOT NULL,
    unit_price    DECIMAL(10, 2) NOT NULL,
    subtotal      DECIMAL(12, 2) NOT NULL,

    CONSTRAINT chk_order_items_qty CHECK (quantity > 0),
    CONSTRAINT chk_order_items_price CHECK (unit_price > 0),
    CONSTRAINT chk_order_items_subtotal CHECK (subtotal = ROUND(quantity * unit_price, 2)),
    CONSTRAINT uq_order_items_order_product UNIQUE (order_id, product_id),
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id)
        REFERENCES products (product_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 6. PAYMENTS TABLE
-- Stores payment attempts, methods, statuses, and unique transaction references.
-- ----------------------------------------------------------------------------
CREATE TABLE payments (
    payment_id            INT AUTO_INCREMENT PRIMARY KEY,
    order_id              INT NOT NULL,
    payment_date          DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    payment_method        VARCHAR(30) NOT NULL,
    payment_amount        DECIMAL(12, 2) NOT NULL,
    payment_status        VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    transaction_reference VARCHAR(100),

    CONSTRAINT uq_payments_tx_ref UNIQUE (transaction_reference),
    CONSTRAINT chk_payments_method CHECK (
        payment_method IN ('UPI', 'CREDIT_CARD', 'DEBIT_CARD', 'NET_BANKING', 'CASH_ON_DELIVERY')
    ),
    CONSTRAINT chk_payments_amount CHECK (payment_amount > 0),
    CONSTRAINT chk_payments_status CHECK (
        payment_status IN ('PENDING', 'SUCCESS', 'FAILED', 'REFUNDED')
    ),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id)
        REFERENCES orders (order_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- Confirm all tables were created
SHOW TABLES;
