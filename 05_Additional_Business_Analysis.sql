-- Analyse one-time and repeat customers using delivered orders.

WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    WHERE o.order_status = 'delivered'
    GROUP BY c.customer_unique_id
)

SELECT
    CASE
        WHEN total_orders = 1 THEN 'One-time Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,

    COUNT(*) AS total_customers,

    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM customer_orders),
        2
    ) AS customer_percentage,

    SUM(total_orders) AS total_delivered_orders

FROM customer_orders
GROUP BY customer_type
ORDER BY total_customers DESC;



-- Analyse product category performance using delivered orders and product revenue.

WITH category_sales AS (
    SELECT
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unclassified / Missing Product'
        ) AS product_category,

        COUNT(*) AS units_sold,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        ROUND(SUM(oi.price), 2) AS total_revenue

    FROM order_items oi
    JOIN orders o
        ON oi.order_id = o.order_id
    LEFT JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name

    WHERE o.order_status = 'delivered'

    GROUP BY product_category
)

SELECT
    product_category,
    units_sold,
    total_orders,
    total_revenue,

    ROUND(
        total_revenue * 100.0 /
        SUM(total_revenue) OVER (), 2
    ) AS revenue_percentage

FROM category_sales
ORDER BY total_revenue DESC
LIMIT 10;



-- Analyse seller performance using delivered orders and product revenue.

SELECT
    COALESCE(s.seller_id, 'Unknown / Missing Seller') AS seller_id,
    MAX(s.seller_city) AS seller_city,
    MAX(s.seller_state) AS seller_state,
    COUNT(*) AS units_sold,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(DISTINCT oi.product_id) AS unique_products,
    ROUND(SUM(oi.price), 2) AS total_revenue,

    ROUND(
        SUM(oi.price) / COUNT(DISTINCT oi.order_id), 2
    ) AS revenue_per_order,

    ROUND(
        SUM(oi.price) * 100.0 /
        (
            SELECT SUM(oi2.price)
            FROM order_items oi2
            JOIN orders o2
                ON oi2.order_id = o2.order_id
            WHERE o2.order_status = 'delivered'
        ), 2
    ) AS revenue_percentage

FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
LEFT JOIN sellers s
    ON oi.seller_id = s.seller_id

WHERE o.order_status = 'delivered'

GROUP BY s.seller_id
ORDER BY total_revenue DESC
LIMIT 10;



-- Identify sellers generating above-average delivered revenue.

WITH seller_revenue AS (
    SELECT
        s.seller_id,
        s.seller_city,
        s.seller_state,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        COUNT(oi.product_id) AS units_sold,
        SUM(oi.price) AS total_revenue
    FROM sellers s
    JOIN order_items oi
        ON s.seller_id = oi.seller_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY
        s.seller_id,
        s.seller_city,
        s.seller_state
)

SELECT
    seller_id,
    seller_city,
    seller_state,
    total_orders,
    units_sold,
    ROUND(total_revenue, 2) AS total_revenue,

    ROUND(
        (SELECT AVG(total_revenue) FROM seller_revenue), 2
    ) AS average_seller_revenue

FROM seller_revenue
WHERE total_revenue > (
    SELECT AVG(total_revenue)
    FROM seller_revenue
)
ORDER BY total_revenue DESC;



-- Analyse order basket size and purchasing patterns.

WITH order_baskets AS (
    SELECT
        oi.order_id,
        COUNT(*) AS items_per_order,
        SUM(oi.price) AS order_value
    FROM order_items oi
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY oi.order_id
),

basket_categories AS (
    SELECT
        CASE
            WHEN items_per_order = 1 THEN '1. Single Item'
            WHEN items_per_order BETWEEN 2 AND 3 THEN '2. 2-3 Items'
            WHEN items_per_order BETWEEN 4 AND 5 THEN '3. 4-5 Items'
            ELSE '4. 6+ Items'
        END AS basket_size,
        items_per_order,
        order_value
    FROM order_baskets
)

SELECT
    basket_size,
    COUNT(*) AS total_orders,
    ROUND(AVG(items_per_order), 2) AS average_items_per_order,
    ROUND(SUM(order_value), 2) AS total_revenue,
    ROUND(AVG(order_value), 2) AS average_order_value,

    ROUND(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2
    ) AS order_percentage

FROM basket_categories
GROUP BY basket_size
ORDER BY basket_size;



-- Analyse seller-level delivery performance.

WITH seller_orders AS (
    SELECT DISTINCT
        seller_id,
        order_id
    FROM order_items
),

seller_delivery AS (
    SELECT
        so.seller_id,
        so.order_id,
        o.order_delivered_customer_date,
        o.order_estimated_delivery_date,
        o.order_purchase_timestamp

    FROM seller_orders so
    JOIN orders o
        ON so.order_id = o.order_id

    WHERE o.order_status = 'delivered'
      AND o.order_delivered_customer_date IS NOT NULL
      AND o.order_estimated_delivery_date IS NOT NULL
)

SELECT
    COALESCE(sd.seller_id, 'Unknown / Missing Seller') AS seller_id,
    MAX(s.seller_city) AS seller_city,
    MAX(s.seller_state) AS seller_state,

    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN sd.order_delivered_customer_date >
                 sd.order_estimated_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS late_orders,

    ROUND(
        SUM(
            CASE
                WHEN sd.order_delivered_customer_date >
                     sd.order_estimated_delivery_date
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage,

    ROUND(
        AVG(DATEDIFF(
            sd.order_delivered_customer_date,
            sd.order_purchase_timestamp
        )), 2
    ) AS average_delivery_days

FROM seller_delivery sd

LEFT JOIN sellers s
    ON sd.seller_id = s.seller_id

GROUP BY sd.seller_id

HAVING COUNT(*) >= 50

ORDER BY late_delivery_percentage DESC

LIMIT 10;



-- Identify product categories earning above-average revenue.

WITH category_sales AS (
    SELECT
        COALESCE(
            NULLIF(ct.product_category_name_english, ''),
            NULLIF(p.product_category_name, ''),
            'Unclassified'
        ) AS product_category,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY
        COALESCE(
            NULLIF(ct.product_category_name_english, ''),
            NULLIF(p.product_category_name, ''),
            'Unclassified'
        )
)

SELECT
    product_category,
    total_orders,
    ROUND(total_revenue, 2) AS total_revenue,

    ROUND(
        (SELECT AVG(total_revenue) FROM category_sales), 2
    ) AS average_category_revenue

FROM category_sales
WHERE total_revenue > (
    SELECT AVG(total_revenue)
    FROM category_sales
)
ORDER BY total_revenue DESC;
