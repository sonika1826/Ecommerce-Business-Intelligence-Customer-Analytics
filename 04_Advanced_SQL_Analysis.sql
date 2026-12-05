-- Analyse month-over-month revenue growth using a recursive CTE and LAG().

WITH RECURSIVE month_calendar (month_start, max_month) AS (
    SELECT
        DATE_FORMAT(MIN(order_purchase_timestamp), '%Y-%m-01'),
        DATE_FORMAT(MAX(order_purchase_timestamp), '%Y-%m-01')
    FROM orders
    WHERE order_status = 'delivered'

    UNION ALL

    SELECT
        DATE_FORMAT(
            DATE_ADD(
                STR_TO_DATE(month_start, '%Y-%m-%d'),
                INTERVAL 1 MONTH
            ),
            '%Y-%m-01'
        ),
        max_month
    FROM month_calendar
    WHERE month_start < max_month
),

monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01') AS month_start,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS monthly_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m-01')
),

monthly_metrics AS (
    SELECT
        mc.month_start,
        COALESCE(ms.total_orders, 0) AS total_orders,
        COALESCE(ms.monthly_revenue, 0) AS monthly_revenue
    FROM month_calendar mc
    LEFT JOIN monthly_sales ms
        ON mc.month_start = ms.month_start
),

revenue_comparison AS (
    SELECT
        month_start,
        total_orders,
        monthly_revenue,
        LAG(monthly_revenue) OVER (
            ORDER BY month_start
        ) AS previous_month_revenue
    FROM monthly_metrics
)

SELECT
    LEFT(month_start, 7) AS sales_month,
    total_orders,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(previous_month_revenue, 2) AS previous_month_revenue,
    ROUND(
        monthly_revenue - previous_month_revenue, 2
    ) AS revenue_change,
    CASE
        WHEN previous_month_revenue IS NULL
          OR previous_month_revenue = 0
        THEN NULL
        ELSE ROUND(
            (monthly_revenue - previous_month_revenue)
            * 100.0 / previous_month_revenue, 2
        )
    END AS revenue_growth_percentage
FROM revenue_comparison
ORDER BY month_start;



-- Rank the top 10 individual products by revenue using DENSE_RANK().

WITH product_sales AS (
    SELECT
        oi.product_id,
        COALESCE(
            ct.product_category_name_english,
            p.product_category_name,
            'Unclassified'
        ) AS product_category,
        COUNT(*) AS units_sold,
        COUNT(DISTINCT oi.order_id) AS total_orders,
        SUM(oi.price) AS total_revenue
    FROM order_items oi
    JOIN orders o
        ON oi.order_id = o.order_id
    LEFT JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY
        oi.product_id,
        product_category
),

ranked_products AS (
    SELECT
        product_id,
        product_category,
        units_sold,
        total_orders,
        ROUND(total_revenue, 2) AS total_revenue,
        DENSE_RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_sales
)

SELECT
    revenue_rank,
    product_id,
    product_category,
    units_sold,
    total_orders,
    total_revenue
FROM ranked_products
WHERE revenue_rank <= 10
ORDER BY revenue_rank;


-- Analyse monthly revenue and cumulative revenue growth.

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS sales_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS monthly_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)

SELECT
    sales_month,
    total_orders,
    ROUND(monthly_revenue, 2) AS monthly_revenue,
    ROUND(
        SUM(monthly_revenue) OVER (
            ORDER BY sales_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ), 2
    ) AS cumulative_revenue,
    ROUND(
        SUM(monthly_revenue) OVER (
            ORDER BY sales_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) * 100.0 /
        SUM(monthly_revenue) OVER (), 2
    ) AS cumulative_revenue_percentage
FROM monthly_sales
ORDER BY sales_month;



-- Rank the top 3 product categories by revenue within each state.

WITH category_state_sales AS (
    SELECT
        c.customer_state,
        COALESCE(
            NULLIF(ct.product_category_name_english, ''),
            NULLIF(p.product_category_name, ''),
            'Unclassified'
        ) AS product_category,
        COUNT(DISTINCT o.order_id) AS total_orders,
        SUM(oi.price) AS category_revenue
    FROM orders o
    JOIN customers c
        ON o.customer_id = c.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    LEFT JOIN category_translation ct
        ON p.product_category_name = ct.product_category_name
    WHERE o.order_status = 'delivered'
    GROUP BY
        c.customer_state,
        COALESCE(
            NULLIF(ct.product_category_name_english, ''),
            NULLIF(p.product_category_name, ''),
            'Unclassified'
        )
),

ranked_categories AS (
    SELECT
        customer_state,
        product_category,
        total_orders,
        category_revenue,
        RANK() OVER (
            PARTITION BY customer_state
            ORDER BY category_revenue DESC
        ) AS category_rank
    FROM category_state_sales
)

SELECT
    customer_state,
    product_category,
    total_orders,
    ROUND(category_revenue, 2) AS category_revenue,
    category_rank
FROM ranked_categories
WHERE category_rank <= 3
ORDER BY customer_state, category_rank;




