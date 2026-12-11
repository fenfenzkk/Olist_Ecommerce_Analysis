-- 州级履约表现：只纳入已交付且有预计/实际送达日期的订单
-- 每州至少 100 笔有效订单，降低极小样本带来的误读
SELECT
    customer_state,
    COUNT(*) AS eligible_delivered_orders,
    SUM(CASE WHEN DATEDIFF(delivered_customer_time, estimated_delivery_time) > 0 THEN 1 ELSE 0 END) AS late_orders,
    ROUND(
        SUM(CASE WHEN DATEDIFF(delivered_customer_time, estimated_delivery_time) > 0 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS late_delivery_rate,
    ROUND(AVG(DATEDIFF(delivered_customer_time, purchase_time)), 2) AS avg_delivery_days,
    ROUND(AVG(CASE WHEN review_count > 0 THEN avg_review_score END), 2) AS avg_review_score,
    SUM(CASE WHEN review_count > 0 THEN 1 ELSE 0 END) AS reviewed_orders
FROM view_order_analysis
WHERE order_status = 'delivered'
  AND delivered_customer_time IS NOT NULL
  AND estimated_delivery_time IS NOT NULL
GROUP BY customer_state
HAVING COUNT(*) >= 100
ORDER BY late_delivery_rate DESC, eligible_delivered_orders DESC;
