-- Phase 4: Analyse the relationship between delivery performance and customer satisfaction.

SELECT
    CASE
        WHEN o.order_delivered_customer_date <= o.order_estimated_delivery_date
            THEN 'On Time / Early'
        ELSE 'Late'
    END AS delivery_performance,

    COUNT(*) AS total_reviews,

    COUNT(DISTINCT r.order_id) AS reviewed_orders,

    ROUND(AVG(r.review_score), 2) AS average_review_score,

    ROUND(
        SUM(CASE WHEN r.review_score <= 2 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS low_rating_percentage

FROM reviews r
JOIN orders o
    ON r.order_id = o.order_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL
  AND r.review_score BETWEEN 1 AND 5

GROUP BY delivery_performance
ORDER BY average_review_score DESC;



-- Phase 4: Analyse geographical sales performance by customer state.

SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers,
    ROUND(SUM(oi.price), 2) AS total_revenue,

    ROUND(
        SUM(oi.price) * 100.0 /
        SUM(SUM(oi.price)) OVER (), 2
    ) AS revenue_percentage

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_state

ORDER BY total_revenue DESC;




-- Phase 4: Analyse delivery performance across Brazilian states.

SELECT
    c.customer_state,

    COUNT(*) AS total_delivered_orders,

    SUM(
        CASE
            WHEN o.order_delivered_customer_date >
                 o.order_estimated_delivery_date
            THEN 1
            ELSE 0
        END
    ) AS late_orders,

    ROUND(
        SUM(
            CASE
                WHEN o.order_delivered_customer_date >
                     o.order_estimated_delivery_date
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS late_delivery_percentage,

    ROUND(
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_purchase_timestamp
            )
        ), 2
    ) AS average_delivery_days

FROM orders o
JOIN customers c
    ON o.customer_id = c.customer_id

WHERE o.order_status = 'delivered'
  AND o.order_delivered_customer_date IS NOT NULL
  AND o.order_estimated_delivery_date IS NOT NULL

GROUP BY c.customer_state

ORDER BY late_delivery_percentage DESC;



-- Phase 4: Analyse delivered order activity and revenue by weekday.

WITH order_level_sales AS (
    SELECT
        o.order_id,
        WEEKDAY(o.order_purchase_timestamp) AS weekday_number,
        DAYNAME(o.order_purchase_timestamp) AS purchase_weekday,
        SUM(oi.price) AS order_value

    FROM orders o

    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'delivered'

    GROUP BY
        o.order_id,
        WEEKDAY(o.order_purchase_timestamp),
        DAYNAME(o.order_purchase_timestamp)
)

SELECT
    purchase_weekday,
    COUNT(*) AS total_orders,
    ROUND(SUM(order_value), 2) AS total_revenue,
    ROUND(AVG(order_value), 2) AS average_order_value

FROM order_level_sales

GROUP BY weekday_number, purchase_weekday

ORDER BY weekday_number;



-- Phase 4: Compare customer satisfaction across product categories.

WITH order_reviews AS (
    SELECT
        order_id,
        AVG(review_score) AS average_review_score
    FROM reviews
    WHERE review_score BETWEEN 1 AND 5
    GROUP BY order_id
),

order_categories AS (
    SELECT DISTINCT
        oi.order_id,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unclassified / Missing Product'
        ) AS product_category
    FROM order_items oi
    JOIN orders o
        ON oi.order_id = o.order_id
    LEFT JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    WHERE o.order_status = 'delivered'
)

SELECT
    oc.product_category,
    COUNT(*) AS reviewed_orders,
    ROUND(AVG(r.average_review_score), 2) AS average_rating,
    ROUND(
        SUM(CASE
            WHEN r.average_review_score <= 2 THEN 1
            ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS low_rating_percentage

FROM order_categories oc
JOIN order_reviews r
    ON oc.order_id = r.order_id

GROUP BY oc.product_category
HAVING COUNT(*) >= 100
ORDER BY average_rating ASC
LIMIT 15;




-- Phase 4: Analyse shipping costs and freight-to-product-revenue ratio by state.

SELECT
    c.customer_state,

    COUNT(DISTINCT o.order_id) AS total_orders,

    ROUND(SUM(oi.price), 2) AS product_revenue,

    ROUND(SUM(oi.freight_value), 2) AS total_freight,

    ROUND(AVG(oi.freight_value), 2) AS average_freight_per_item,

    ROUND(
        SUM(oi.freight_value) * 100.0 /
        NULLIF(SUM(oi.price), 0), 2
    ) AS freight_percentage_of_revenue

FROM orders o

JOIN customers c
    ON o.customer_id = c.customer_id

JOIN order_items oi
    ON o.order_id = oi.order_id

WHERE o.order_status = 'delivered'

GROUP BY c.customer_state

ORDER BY freight_percentage_of_revenue DESC;



-- Phase 4: Analyse payment value and customer preferences by instalment group.

WITH payment_groups AS (
    SELECT
        CASE
            WHEN payment_installments = 1 THEN '1. Single Instalment'
            WHEN payment_installments BETWEEN 2 AND 3 THEN '2. 2-3 Instalments'
            WHEN payment_installments BETWEEN 4 AND 6 THEN '3. 4-6 Instalments'
            WHEN payment_installments BETWEEN 7 AND 12 THEN '4. 7-12 Instalments'
            ELSE '5. 13+ Instalments'
        END AS instalment_group,

        order_id,
        payment_value

    FROM payments
)

SELECT
    instalment_group,
    COUNT(*) AS payment_records,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(payment_value), 2) AS total_payment_value,
    ROUND(AVG(payment_value), 2) AS average_payment_value,

    ROUND(
        SUM(payment_value) * 100.0 /
        (SELECT SUM(payment_value) FROM payments), 2
    ) AS payment_value_percentage

FROM payment_groups

GROUP BY instalment_group
ORDER BY instalment_group;




-- Phase 4: Compare payment methods and instalment behaviour.

SELECT
    payment_type,

    COUNT(*) AS payment_records,

    COUNT(DISTINCT order_id) AS total_orders,

    SUM(
        CASE
            WHEN payment_installments > 1 THEN 1
            ELSE 0
        END
    ) AS instalment_payment_records,

    ROUND(
        SUM(
            CASE
                WHEN payment_installments > 1 THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*), 2
    ) AS instalment_usage_percentage,

    ROUND(SUM(payment_value), 2) AS total_payment_value,

    ROUND(AVG(payment_value), 2) AS average_payment_value

FROM payments

GROUP BY payment_type

ORDER BY total_payment_value DESC;




