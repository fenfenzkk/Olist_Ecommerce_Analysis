WITH customer_orders AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS order_count
    FROM view_order_analysis
    WHERE order_status = 'delivered'
      AND customer_unique_id IS NOT NULL
    GROUP BY customer_unique_id
)

SELECT
    COUNT(*) AS total_customers,

    SUM(CASE
        WHEN order_count = 1 THEN 1
        ELSE 0
    END) AS one_time_customers,

    SUM(CASE
        WHEN order_count >= 2 THEN 1
        ELSE 0
    END) AS repeat_customers,

    ROUND(
        SUM(CASE WHEN order_count >= 2 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS repeat_customer_rate,

    SUM(order_count) AS total_delivered_orders,

    SUM(CASE
        WHEN order_count >= 2 THEN order_count
        ELSE 0
    END) AS repeat_customer_orders,

    ROUND(
        SUM(CASE WHEN order_count >= 2 THEN order_count ELSE 0 END)
        * 100.0 / SUM(order_count),
        2
    ) AS repeat_order_share

FROM customer_orders;