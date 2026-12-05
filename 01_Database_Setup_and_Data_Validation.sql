USE ecommerce_analytics;

SHOW TABLES;


-- Identify existing foreign key relationships in the database.

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE CONSTRAINT_SCHEMA = 'ecommerce_analytics'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;



-- Create customers table to store customer details for e-commerce analysis.

CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(100),
    customer_state CHAR(2)
);


-- Import customer records from the Olist CSV dataset.

LOAD DATA LOCAL INFILE 'C:/Users/sonik/OneDrive/Desktop/Ecommerce_SQL_Project/olist_customers_dataset.csv'
INTO TABLE customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(customer_id, customer_unique_id, customer_zip_code_prefix, customer_city, customer_state);

-- Verify all foreign key relationships

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    CONSTRAINT_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE CONSTRAINT_SCHEMA = 'ecommerce_analytics'
  AND REFERENCED_TABLE_NAME IS NOT NULL
  ORDER BY TABLE_NAME;
  


-- Create orders table to analyse order status, purchase dates and delivery performance.

CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(30),
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME
);


-- Import order records from the Olist orders CSV dataset.

LOAD DATA LOCAL INFILE 'C:/Users/sonik/OneDrive/Desktop/Ecommerce_SQL_Project/olist_orders_dataset.csv'
INTO TABLE orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, customer_id, order_status, order_purchase_timestamp,
 @approved, @carrier, @delivered, order_estimated_delivery_date)
SET
order_approved_at = NULLIF(@approved, ''),
order_delivered_carrier_date = NULLIF(@carrier, ''),
order_delivered_customer_date = NULLIF(@delivered, '');



-- Create order_items table to analyse products, sales values and shipping costs.

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date DATETIME,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),
    PRIMARY KEY (order_id, order_item_id)
);


-- Import order item records from the Olist CSV dataset.

LOAD DATA LOCAL INFILE 'C:/Users/sonik/OneDrive/Desktop/Ecommerce_SQL_Project/olist_order_items_dataset.csv'
INTO TABLE order_items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, order_item_id, product_id, seller_id, shipping_limit_date, price, freight_value);




-- Create payments table to analyse payment methods, instalments and revenue.

CREATE TABLE payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(10,2),
    PRIMARY KEY (order_id, payment_sequential)
);


-- Import payment records from the Olist payments CSV dataset.

LOAD DATA LOCAL INFILE 'C:/Users/sonik/OneDrive/Desktop/Ecommerce_SQL_Project/olist_order_payments_dataset.csv'
INTO TABLE payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(order_id, payment_sequential, payment_type, payment_installments, payment_value);



-- Recreate reviews table and import all customer review records.
-- Uses an auto-increment ID because review_id contains duplicates.

DROP TABLE IF EXISTS reviews;

CREATE TABLE reviews (
    review_record_id BIGINT AUTO_INCREMENT PRIMARY KEY,
    review_id VARCHAR(50),
    order_id VARCHAR(50),
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME
);

LOAD DATA LOCAL INFILE 'C:/Users/sonik/OneDrive/Desktop/Ecommerce_SQL_Project/olist_order_reviews_dataset.csv'
INTO TABLE reviews
CHARACTER SET utf8mb4
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(review_id, order_id, review_score, review_comment_title,
 review_comment_message, review_creation_date, review_answer_timestamp);
 
 
 -- Verify the total number of successfully imported reviews.

SELECT COUNT(*) AS total_reviews
FROM reviews;


-- Create products table to store product details, categories and dimensions.

CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);


-- Import product records using the CSV line-ending format.

LOAD DATA LOCAL INFILE 'C:/Users/sonik/OneDrive/Desktop/Ecommerce_SQL_Project/olist_products_dataset.csv'
INTO TABLE products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_id, product_category_name,
 @name_length, @description_length, @photos_qty,
 @weight, @length, @height, @width)
SET
product_name_length = NULLIF(@name_length, ''),
product_description_length = NULLIF(@description_length, ''),
product_photos_qty = NULLIF(@photos_qty, ''),
product_weight_g = NULLIF(@weight, ''),
product_length_cm = NULLIF(@length, ''),
product_height_cm = NULLIF(@height, ''),
product_width_cm = NULLIF(@width, '');


-- Verify the number of product records imported.

SELECT COUNT(*) AS total_products
FROM products;


-- Create sellers table to store seller details and location information.

CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INT,
    seller_city VARCHAR(100),
    seller_state CHAR(2)
);


-- Import seller details and location information from the Olist CSV dataset.

LOAD DATA LOCAL INFILE 'C:/Users/sonik/OneDrive/Desktop/Ecommerce_SQL_Project/olist_sellers_dataset.csv'
INTO TABLE sellers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(seller_id, seller_zip_code_prefix, seller_city, seller_state);



-- Create geolocation table to analyse geographical locations and delivery regions.

CREATE TABLE geolocation (
    geolocation_zip_code_prefix VARCHAR(10),
    geolocation_lat DECIMAL(10,8),
    geolocation_lng DECIMAL(11,8),
    geolocation_city VARCHAR(100),
    geolocation_state CHAR(2)
);


-- Import geographical location records from the Olist CSV dataset.

LOAD DATA LOCAL INFILE 'C:/Users/sonik/OneDrive/Desktop/Ecommerce_SQL_Project/olist_geolocation_dataset.csv'
INTO TABLE geolocation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(geolocation_zip_code_prefix, geolocation_lat, geolocation_lng,
 geolocation_city, geolocation_state);
 
 
 
 -- Create category translation table for English product category names.

CREATE TABLE category_translation (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);


-- Import Portuguese-to-English product category translations.

LOAD DATA LOCAL INFILE 'C:/Users/sonik/OneDrive/Desktop/Ecommerce_SQL_Project/product_category_name_translation.csv'
INTO TABLE category_translation
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
ESCAPED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(product_category_name, product_category_name_english);



-- Verify total imported records across all nine project tables.

SELECT 'customers' AS table_name, COUNT(*) AS total_records FROM customers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payments', COUNT(*) FROM payments
UNION ALL
SELECT 'reviews', COUNT(*) FROM reviews
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'sellers', COUNT(*) FROM sellers
UNION ALL
SELECT 'geolocation', COUNT(*) FROM geolocation
UNION ALL
SELECT 'category_translation', COUNT(*) FROM category_translation;

 
 
 -- Check unmatched IDs across related tables before creating relationships.

SELECT
    'Orders to Customers' AS relationship,
    COUNT(*) AS unmatched_records
FROM orders o
LEFT JOIN customers c ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL

UNION ALL

SELECT
    'Order Items to Orders',
    COUNT(*)
FROM order_items oi
LEFT JOIN orders o ON oi.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'Order Items to Products',
    COUNT(*)
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
WHERE p.product_id IS NULL

UNION ALL

SELECT
    'Order Items to Sellers',
    COUNT(*)
FROM order_items oi
LEFT JOIN sellers s ON oi.seller_id = s.seller_id
WHERE s.seller_id IS NULL

UNION ALL

SELECT
    'Payments to Orders',
    COUNT(*)
FROM payments p
LEFT JOIN orders o ON p.order_id = o.order_id
WHERE o.order_id IS NULL

UNION ALL

SELECT
    'Reviews to Orders',
    COUNT(*)
FROM reviews r
LEFT JOIN orders o ON r.order_id = o.order_id
WHERE o.order_id IS NULL;


-- Identify order items referencing missing products or sellers.

SELECT
    oi.order_id,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    oi.price
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
LEFT JOIN sellers s ON oi.seller_id = s.seller_id
WHERE p.product_id IS NULL
   OR s.seller_id IS NULL;




-- Identify whether each unmatched order item has a missing product or seller.

SELECT
    oi.order_id,
    oi.product_id,
    CASE WHEN p.product_id IS NULL THEN 'Missing' ELSE 'Found' END AS product_status,
    oi.seller_id,
    CASE WHEN s.seller_id IS NULL THEN 'Missing' ELSE 'Found' END AS seller_status
FROM order_items oi
LEFT JOIN products p ON oi.product_id = p.product_id
LEFT JOIN sellers s ON oi.seller_id = s.seller_id
WHERE p.product_id IS NULL
   OR s.seller_id IS NULL;
   


-- Identify existing foreign key relationships in the database.

SELECT
    TABLE_NAME,
    CONSTRAINT_NAME,
    COLUMN_NAME,
    REFERENCED_TABLE_NAME,
    REFERENCED_COLUMN_NAME
FROM information_schema.KEY_COLUMN_USAGE
WHERE CONSTRAINT_SCHEMA = 'ecommerce_analytics'
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;
