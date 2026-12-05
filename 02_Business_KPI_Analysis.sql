-- Analyse overall e-commerce business performance using key business metrics.

SELECT
    (SELECT COUNT(*) FROM orders) AS total_orders,

    (SELECT COUNT(DISTINCT c.customer_unique_id)
     FROM orders o
     JOIN customers c ON o.customer_id = c.customer_id) AS unique_customers,

    (SELECT COUNT(*) FROM products) AS total_products,

    (SELECT COUNT(*) FROM sellers) AS total_sellers,

    (SELECT ROUND(SUM(price), 2) FROM order_items) AS product_sales_revenue,

    (SELECT ROUND(SUM(freight_value), 2) FROM order_items) AS total_freight_charges,

    (SELECT ROUND(SUM(payment_value), 2) FROM payments) AS total_payment_value,

    (SELECT ROUND(SUM(price) / COUNT(DISTINCT order_id), 2)
     FROM order_items) AS average_order_value;
     
     


-- Analyse monthly sales revenue, order volume and average order value.

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS monthly_revenue,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY sales_month;




-- Analyse overall e-commerce business performance using key business metrics.

SELECT
    (SELECT COUNT(*) FROM orders) AS total_orders,

    (SELECT COUNT(DISTINCT c.customer_unique_id)
     FROM orders o
     JOIN customers c ON o.customer_id = c.customer_id) AS unique_customers,

    (SELECT COUNT(*) FROM products) AS total_products,

    (SELECT COUNT(*) FROM sellers) AS total_sellers,

    (SELECT ROUND(SUM(price), 2) FROM order_items) AS product_sales_revenue,

    (SELECT ROUND(SUM(freight_value), 2) FROM order_items) AS total_freight_charges,

    (SELECT ROUND(SUM(payment_value), 2) FROM payments) AS total_payment_value,

    (SELECT ROUND(SUM(price) / COUNT(DISTINCT order_id), 2)
     FROM order_items) AS average_order_value;
     
     

-- Analyse monthly sales revenue, order volume and average order value.

SELECT
    DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(oi.price), 2) AS monthly_revenue,
    ROUND(SUM(oi.price) / COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
ORDER BY sales_month;




