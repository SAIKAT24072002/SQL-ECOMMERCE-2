-- ==========================================
-- E-commerce Database Setup Script
-- ==========================================

-- 1. Create the database if it doesn't exist
CREATE DATABASE IF NOT EXISTS ecommerce;
USE ecommerce;

-- 2. Drop existing tables if they exist to start fresh
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS products;

-- 3. Create customers table
CREATE TABLE customers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    address TEXT NOT NULL
);

-- 4. Create products table (initial structure)
CREATE TABLE products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    description TEXT
);

-- 5. Create orders table (initial structure, referencing customers)
CREATE TABLE orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
);

-- 6. Insert sample data into customers
INSERT INTO customers (name, email, address) VALUES
('Alice Smith', 'alice@example.com', '123 Maple Street, Springfield'),
('Bob Jones', 'bob@example.com', '456 Oak Avenue, Metropolis'),
('Charlie Brown', 'charlie@example.com', '789 Pine Road, Gotham');

-- 7. Insert sample data into products
-- Product C starts with a price of 39.99 (will be updated to 45.00 later)
INSERT INTO products (name, price, description) VALUES
('Product A', 50.00, 'High-quality Product A'),
('Product B', 120.00, 'Premium Product B'),
('Product C', 39.99, 'Standard Product C'),
('Product D', 200.00, 'Luxury Product D');

-- 8. Insert sample data into orders
-- Note: Current date context is July 4, 2026.
-- Order 1: Alice, placed on 2026-07-01 (within 30 days), total 170.00
-- Order 2: Bob, placed on 2026-06-28 (within 30 days), total 39.99
-- Order 3: Alice, placed on 2026-05-15 (older than 30 days), total 50.00
-- Order 4: Charlie, placed on 2026-07-02 (within 30 days), total 200.00
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
(1, '2026-07-01', 170.00),
(2, '2026-06-28', 39.99),
(1, '2026-05-15', 50.00),
(3, '2026-07-02', 200.00);

-- ==========================================
-- Database Normalization (Step 9 of queries)
-- ==========================================

-- Create the order_items table to resolve the many-to-many relationship
-- between orders and products. This is the standard relational design where
-- order_items references orders and products.
CREATE TABLE order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);

-- Insert sample records into order_items to link the original orders to products:
-- Order 1 (170.00) contains Product A (50.00) and Product B (120.00)
-- Order 2 (39.99) contains Product C (39.99)
-- Order 3 (50.00) contains Product A (50.00)
-- Order 4 (200.00) contains Product D (200.00)
INSERT INTO order_items (order_id, product_id, quantity, price) VALUES
(1, 1, 1, 50.00),  -- Order 1, Product A
(1, 2, 1, 120.00), -- Order 1, Product B
(2, 3, 1, 39.99),  -- Order 2, Product C
(3, 1, 1, 50.00),  -- Order 3, Product A
(4, 4, 1, 200.00); -- Order 4, Product D
