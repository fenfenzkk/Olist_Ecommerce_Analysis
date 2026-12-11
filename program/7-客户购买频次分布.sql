-- 客户购买频次分布：仅统计已交付订单，按 customer_unique_id 识别客户
WITH customer_orders AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS delivered_order_count
    FROM view_order_analysis
    WHERE order_status = 'delivered'
      AND customer_unique_id IS NOT NULL
    GROUP BY customer_unique_id
),
customer_segments AS (
    SELECT
        CASE
            WHEN delivered_order_count = 1 THEN '1次'
            WHEN delivered_order_count = 2 THEN '2次'
            WHEN delivered_order_count = 3 THEN '3次'
            ELSE '4次及以上'
        END AS purchase_frequency,
        CASE
            WHEN delivered_order_count = 1 THEN 1
            WHEN delivered_order_count = 2 THEN 2
            WHEN delivered_order_count = 3 THEN 3
            ELSE 4
        END AS sort_order,
        COUNT(*) AS customer_count,
        SUM(delivered_order_count) AS delivered_order_count
    FROM customer_orders
    GROUP BY sort_order, purchase_frequency
)
SELECT
    purchase_frequency,
    customer_count,
    ROUND(customer_count * 100.0 / SUM(customer_count) OVER (), 2) AS customer_percentage,
    delivered_order_count,
    ROUND(delivered_order_count * 100.0 / SUM(delivered_order_count) OVER (), 2) AS order_percentage
FROM customer_segments
ORDER BY sort_order;

-- 真正的二次及以后购买订单：每位客户订单数减去其首单
WITH customer_orders AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS delivered_order_count
    FROM view_order_analysis
    WHERE order_status = 'delivered'
      AND customer_unique_id IS NOT NULL
    GROUP BY customer_unique_id
)
SELECT
    SUM(delivered_order_count - 1) AS repeat_orders_after_first,
    ROUND(SUM(delivered_order_count - 1) * 100.0 / SUM(delivered_order_count), 2) AS repeat_order_rate
FROM customer_orders
WHERE delivered_order_count >= 1;
