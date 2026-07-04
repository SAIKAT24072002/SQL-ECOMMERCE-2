-- ==============================================================================
-- E-commerce Database Queries
-- ==============================================================================

USE ecommerce;

-- ------------------------------------------------------------------------------
-- 1. Retrieve all customers who have placed an order in the last 30 days.
-- ------------------------------------------------------------------------------
-- Description:
-- Joins the customers and orders tables. Filters by orders placed in the last 30 days
-- using CURDATE() and INTERVAL. DISTINCT is used to ensure each customer is listed once.
SELECT DISTINCT c.id, c.name, c.email, c.address
FROM customers c
JOIN orders o ON c.id = o.customer_id
WHERE o.order_date >= CURDATE() - INTERVAL 30 DAY;


-- ------------------------------------------------------------------------------
-- 2. Get the total amount of all orders placed by each customer.
-- ------------------------------------------------------------------------------
-- Description:
-- Performs a LEFT JOIN to ensure customers with zero orders are still listed.
-- Uses SUM(o.total_amount) grouped by customer ID/name.
-- COALESCE handles NULL sums for customers without orders, converting them to 0.00.
SELECT c.id, c.name, COALESCE(SUM(o.total_amount), 0.00) AS total_amount_spent
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
GROUP BY c.id, c.name;


-- ------------------------------------------------------------------------------
-- 3. Update the price of Product C to 45.00.
-- ------------------------------------------------------------------------------
-- Description:
-- Standard UPDATE statement modifying the 'price' field for rows matching 'Product C'.
UPDATE products
SET price = 45.00
WHERE name = 'Product C';


-- ------------------------------------------------------------------------------
-- 4. Add a new column discount to the products table.
-- ------------------------------------------------------------------------------
-- Description:
-- Alters the products table structure to add a 'discount' column of type DECIMAL(5,2).
-- Defaults to 0.00 (no discount).
ALTER TABLE products
ADD COLUMN discount DECIMAL(5, 2) DEFAULT 0.00;


-- ------------------------------------------------------------------------------
-- 5. Retrieve the top 3 products with the highest price.
-- ------------------------------------------------------------------------------
-- Description:
-- Orders products in DESCENDING order of price and limits the output to the top 3.
SELECT id, name, price, description
FROM products
ORDER BY price DESC
LIMIT 3;


-- ------------------------------------------------------------------------------
-- 6. Get the names of customers who have ordered Product A.
-- ------------------------------------------------------------------------------
-- Description:
-- Connects customers to products via orders and the normalized order_items table.
-- Filters for products named 'Product A' and uses DISTINCT to avoid duplicate names.
SELECT DISTINCT c.name
FROM customers c
JOIN orders o ON c.id = o.customer_id
JOIN order_items oi ON o.id = oi.order_id
JOIN products p ON oi.product_id = p.id
WHERE p.name = 'Product A';


-- ------------------------------------------------------------------------------
-- 7. Join the orders and customers tables to retrieve the customer's name and order date for each order.
-- ------------------------------------------------------------------------------
-- Description:
-- Performs an INNER JOIN between orders and customers on the matching customer_id.
SELECT c.name AS customer_name, o.order_date
FROM orders o
JOIN customers c ON o.customer_id = c.id;


-- ------------------------------------------------------------------------------
-- 8. Retrieve the orders with a total amount greater than 150.00.
-- ------------------------------------------------------------------------------
-- Description:
-- Filters rows in the orders table where total_amount exceeds 150.00.
SELECT id, customer_id, order_date, total_amount
FROM orders
WHERE total_amount > 150.00;


-- ------------------------------------------------------------------------------
-- 9. Normalize the database by creating a separate table for order items.
-- ------------------------------------------------------------------------------
-- Description/Design Note:
-- The request mentions "updating the orders table to reference the order_items table".
-- In relational normalization (Third Normal Form / 3NF), establishing a 1-to-many 
-- relationship between orders and their items requires the child table (order_items)
-- to contain a foreign key referencing the parent table (orders.id). 
-- Making orders reference order_items directly would break relational integrity, 
-- because an order has multiple items, resulting in duplicate order details.
-- The statement below shows the standard relational normalization:
CREATE TABLE IF NOT EXISTS order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    price DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE
);


-- ------------------------------------------------------------------------------
-- 10. Retrieve the average total of all orders.
-- ------------------------------------------------------------------------------
-- Description:
-- Uses the AVG() aggregate function to compute the average of the total_amount column in orders.
SELECT AVG(total_amount) AS average_order_total
FROM orders;
