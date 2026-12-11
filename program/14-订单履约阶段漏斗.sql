-- 订单履约阶段漏斗（不是浏览/加购/结账转化漏斗）
-- 以全部下单记录为起点，使用时间戳判断是否到达各阶段；数据集截尾会影响末期订单
WITH funnel_flags AS (
    SELECT
        order_id,
        DATE_FORMAT(purchase_time, '%Y-%m') AS purchase_month,
        order_status,
        CASE WHEN approved_time IS NOT NULL THEN 1 ELSE 0 END AS approved_flag,
        CASE WHEN delivered_carrier_time IS NOT NULL THEN 1 ELSE 0 END AS carrier_handoff_flag,
        CASE WHEN delivered_customer_time IS NOT NULL THEN 1 ELSE 0 END AS delivered_flag
    FROM view_order_analysis
    WHERE purchase_time IS NOT NULL
)
SELECT
    COALESCE(purchase_month, 'ALL') AS purchase_month,
    COUNT(*) AS placed_orders,
    SUM(approved_flag) AS approved_orders,
    ROUND(SUM(approved_flag) * 100.0 / COUNT(*), 2) AS placed_to_approved_rate,
    SUM(carrier_handoff_flag) AS carrier_handoff_orders,
    ROUND(SUM(carrier_handoff_flag) * 100.0 / COUNT(*), 2) AS placed_to_handoff_rate,
    SUM(delivered_flag) AS delivered_orders,
    ROUND(SUM(delivered_flag) * 100.0 / COUNT(*), 2) AS placed_to_delivered_rate,
    SUM(CASE WHEN order_status = 'canceled' THEN 1 ELSE 0 END) AS canceled_orders,
    SUM(CASE WHEN order_status = 'unavailable' THEN 1 ELSE 0 END) AS unavailable_orders
FROM funnel_flags
GROUP BY purchase_month WITH ROLLUP
ORDER BY purchase_month;
