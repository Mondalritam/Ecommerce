# Database Schema & Normalization Guide (`ecommerce_management`)

## 1. Architecture Overview

The **E-Commerce Database Management System** uses a 6-table relational schema built for **MySQL 8.0+ (InnoDB)**. It separates customer profiles, product categories, product catalog/inventory, order headers, order line items, and payment transactions into normalized tables connected via foreign key constraints.

![E-Commerce ER Diagram](./er_diagram.png)

### Interactive Mermaid ER Diagram

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : "places"
    CATEGORIES ||--o{ PRODUCTS : "contains"
    ORDERS ||--|{ ORDER_ITEMS : "includes"
    PRODUCTS ||--o{ ORDER_ITEMS : "ordered_in"
    ORDERS ||--o{ PAYMENTS : "paid_via"

    CUSTOMERS {
        int customer_id PK
        varchar full_name
        varchar email UK
        varchar phone
        text address
        varchar city
        date registration_date
        varchar account_status
    }
    CATEGORIES {
        int category_id PK
        varchar category_name UK
        text description
    }
    PRODUCTS {
        int product_id PK
        varchar product_name
        int category_id FK
        text description
        decimal price
        int stock_quantity
        date created_at
        varchar product_status
    }
    ORDERS {
        int order_id PK
        int customer_id FK
        datetime order_date
        decimal total_amount
        varchar order_status
    }
    ORDER_ITEMS {
        int order_item_id PK
        int order_id FK
        int product_id FK
        int quantity
        decimal unit_price
        decimal subtotal
    }
    PAYMENTS {
        int payment_id PK
        int order_id FK
        datetime payment_date
        varchar payment_method
        decimal payment_amount
        varchar payment_status
        varchar transaction_reference UK
    }
```

---

## 2. Table Specifications & Constraints

### A. `customers`
Stores registered customer profiles and account statuses.

| Column | Data Type | Constraints | Description |
|---|---|---|---|
| `customer_id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique customer identifier |
| `full_name` | `VARCHAR(100)` | `NOT NULL`, `CHECK (CHAR_LENGTH(TRIM(full_name)) > 0)` | Customer full name |
| `email` | `VARCHAR(150)` | `NOT NULL`, `UNIQUE (uq_customers_email)` | Unique login/contact email |
| `phone` | `VARCHAR(20)` | `NULL` allowed | Contact phone number |
| `address` | `TEXT` | `NULL` allowed | Street shipping address |
| `city` | `VARCHAR(60)` | `NULL` allowed | City of residence |
| `registration_date` | `DATE` | `NOT NULL`, `DEFAULT (CURRENT_DATE)` | Account creation date |
| `account_status` | `VARCHAR(10)` | `NOT NULL`, `DEFAULT 'ACTIVE'`, `CHECK (IN ('ACTIVE','INACTIVE'))` | Account state |

### B. `categories`
Lookup table for product categories.

| Column | Data Type | Constraints | Description |
|---|---|---|---|
| `category_id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique category identifier |
| `category_name` | `VARCHAR(80)` | `NOT NULL`, `UNIQUE (uq_categories_name)` | Category title |
| `description` | `TEXT` | `NULL` allowed | Category summary |

### C. `products`
Stores catalog items, current pricing, and live inventory counts.

| Column | Data Type | Constraints | Description |
|---|---|---|---|
| `product_id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique product identifier |
| `product_name` | `VARCHAR(150)` | `NOT NULL` | Display name |
| `category_id` | `INT` | `NOT NULL`, `FK -> categories(category_id)` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`) | Parent category |
| `description` | `TEXT` | `NULL` allowed | Product details |
| `price` | `DECIMAL(10,2)` | `NOT NULL`, `CHECK (price > 0)` | Current unit price (₹) |
| `stock_quantity` | `INT` | `NOT NULL`, `DEFAULT 0`, `CHECK (stock_quantity >= 0)` | Available inventory |
| `created_at` | `DATE` | `NOT NULL`, `DEFAULT (CURRENT_DATE)` | Catalog listing date |
| `product_status` | `VARCHAR(20)` | `NOT NULL`, `DEFAULT 'AVAILABLE'`, `CHECK (IN ('AVAILABLE','OUT_OF_STOCK','DISCONTINUED'))` | Availability state |

### D. `orders`
Stores order headers and lifecycle status.

| Column | Data Type | Constraints | Description |
|---|---|---|---|
| `order_id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique order identifier |
| `customer_id` | `INT` | `NOT NULL`, `FK -> customers(customer_id)` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`) | Ordering customer |
| `order_date` | `DATETIME` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Order timestamp |
| `total_amount` | `DECIMAL(12,2)` | `NOT NULL`, `DEFAULT 0.00`, `CHECK (total_amount >= 0)` | Sum of `order_items.subtotal` |
| `order_status` | `VARCHAR(20)` | `NOT NULL`, `DEFAULT 'PENDING'`, `CHECK (IN ('PENDING','CONFIRMED','SHIPPED','DELIVERED','CANCELLED'))` | Fulfillment state |

### E. `order_items`
Bridge/junction table resolving the Many-to-Many (`M:N`) relationship between `orders` and `products`.

| Column | Data Type | Constraints | Description |
|---|---|---|---|
| `order_item_id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique line-item identifier |
| `order_id` | `INT` | `NOT NULL`, `FK -> orders(order_id)` (`ON DELETE CASCADE`, `ON UPDATE CASCADE`) | Parent order |
| `product_id` | `INT` | `NOT NULL`, `FK -> products(product_id)` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`) | Purchased product |
| `quantity` | `INT` | `NOT NULL`, `CHECK (quantity > 0)` | Units ordered |
| `unit_price` | `DECIMAL(10,2)` | `NOT NULL`, `CHECK (unit_price > 0)` | Historical price at purchase time |
| `subtotal` | `DECIMAL(12,2)` | `NOT NULL`, `CHECK (subtotal = ROUND(quantity * unit_price, 2))` | Line total |
| *(Composite)* | `(order_id, product_id)` | `UNIQUE (uq_order_items_order_product)` | Prevents duplicate rows for same product in one order |

### F. `payments`
Tracks payment attempts, methods, and gateway transaction references.

| Column | Data Type | Constraints | Description |
|---|---|---|---|
| `payment_id` | `INT` | `PRIMARY KEY`, `AUTO_INCREMENT` | Unique payment identifier |
| `order_id` | `INT` | `NOT NULL`, `FK -> orders(order_id)` (`ON DELETE RESTRICT`, `ON UPDATE CASCADE`) | Associated order |
| `payment_date` | `DATETIME` | `NOT NULL`, `DEFAULT CURRENT_TIMESTAMP` | Payment timestamp |
| `payment_method` | `VARCHAR(30)` | `NOT NULL`, `CHECK (IN ('UPI','CREDIT_CARD','DEBIT_CARD','NET_BANKING','CASH_ON_DELIVERY'))` | Payment channel |
| `payment_amount` | `DECIMAL(12,2)` | `NOT NULL`, `CHECK (payment_amount > 0)` | Amount paid/attempted |
| `payment_status` | `VARCHAR(20)` | `NOT NULL`, `DEFAULT 'PENDING'`, `CHECK (IN ('PENDING','SUCCESS','FAILED','REFUNDED'))` | Payment outcome |
| `transaction_reference` | `VARCHAR(100)` | `UNIQUE (uq_payments_tx_ref)` | Gateway reference ID |

---

## 3. Entity Relationships & Foreign Key Behavior

1. **`customers` (1) $\rightarrow$ (N) `orders`** (`ON DELETE RESTRICT`): A customer can place zero, one, or many orders. Customers with existing orders cannot be deleted to preserve financial history.
2. **`categories` (1) $\rightarrow$ (N) `products`** (`ON DELETE RESTRICT`): A category groups multiple products; a category containing products cannot be deleted directly.
3. **`orders` (1) $\rightarrow$ (N) `order_items`** (`ON DELETE CASCADE`): An order consists of one or more line items. Deleting an order automatically cleans up its dependent line items.
4. **`products` (1) $\rightarrow$ (N) `order_items`** (`ON DELETE RESTRICT`): A product can appear across many historical orders; once ordered, it cannot be deleted (it should be marked `DISCONTINUED` instead).
5. **`orders` (1) $\rightarrow$ (N) `payments`** (`ON DELETE RESTRICT`): Modeling `payments` as `1:N` instead of `1:1` allows recording a `FAILED` payment attempt followed by a `SUCCESS` retry for the same order.

---

## 4. Database Normalization (1NF $\rightarrow$ 2NF $\rightarrow$ 3NF)

Suppose we originally started with a single unnormalized flat spreadsheet:
`Unnormalized_Orders(order_id, order_date, customer_name, customer_email, customer_city, product_names, category_names, quantities, unit_prices, payment_method, payment_status)`

### First Normal Form (1NF) — Atomic Values & No Repeating Groups
* **Problem in unnormalized form**: Storing comma-separated values like `product_names = "Laptop, Mouse"` and `quantities = "1, 1"` violates 1NF.
* **Fix**: Each cell holds a single atomic value, and every table has a Primary Key. Separating line items into `order_items` ensures one row per `(order_id, product_id)`.

### Second Normal Form (2NF) — No Partial Dependencies
* **Prerequisite**: Table is in 1NF and every non-key attribute depends on the **entire** primary key.
* **Problem if combined**: If `order_items` stored `(order_id, product_id, customer_name, product_name, quantity)`, then `customer_name` depends only on `order_id` and `product_name` depends only on `product_id` — partial dependencies on a composite key.
* **Fix**: Move order/customer header attributes to `orders` and `customers`, and product attributes (`product_name`, current `price`) to `products`. Keep only attributes depending on the specific order-product pair (`quantity`, `unit_price`, `subtotal`) in `order_items`.
* **Why `unit_price` stays in `order_items`**: It represents the price *at the time of that specific order*, so future price updates in `products` do not alter historical invoices.

### Third Normal Form (3NF) — No Transitive Dependencies
* **Prerequisite**: Table is in 2NF and no non-key column depends on another non-key column.
* **Examples in our schema**:
  * Storing `category_name` and `category_description` inside `products` would create a transitive dependency (`product_id -> category_id -> category_description`). Moving them into `categories` eliminates duplication.
  * Storing `full_name`, `email`, and `city` inside `orders` would depend transitively on `order_id -> customer_id -> email`. Moving them to `customers` achieves 3NF.

### How Normalization Prevents Data Anomalies
1. **Insertion Anomaly**: Without a separate `categories` or `products` table, you could not register a new product or category until someone ordered it. With separate tables, we can add Categories (e.g., `Accessories`) and Customers (e.g., Pooja Singh) independently of orders.
2. **Update Anomaly**: If Customer 1 changes their phone number or city, we update **one row** in `customers` rather than dozens of historical rows in `orders`.
3. **Deletion Anomaly**: If Order 7 is cancelled or deleted, we do not lose the product record for `PowerMax Motorized Treadmill` or the customer record for `Vikram Patel`, because they live in their own tables.
