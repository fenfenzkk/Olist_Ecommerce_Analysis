-- 按预计送达日期划分已交付订单，比较订单评分
-- 延误天数 > 0 表示晚于预计送达日期；< 0 表示提前送达
WITH delivered AS (
    SELECT
        order_id,
        DATEDIFF(delivered_customer_time, purchase_time) AS delivery_days,
        DATEDIFF(delivered_customer_time, estimated_delivery_time) AS delay_days,
        avg_review_score,
        review_count
    FROM view_order_analysis
    WHERE order_status = 'delivered'
      AND delivered_customer_time IS NOT NULL
      AND estimated_delivery_time IS NOT NULL
),
classified AS (
    SELECT
        *,
        CASE
            WHEN delay_days > 0 THEN '晚于预计送达'
            WHEN delay_days <= 0 THEN '按时或提前送达'
        END AS delivery_group
    FROM delivered
)
SELECT
    delivery_group,
    COUNT(*) AS delivered_orders,
    ROUND(AVG(delivery_days), 2) AS avg_delivery_days,
    ROUND(AVG(delay_days), 2) AS avg_days_vs_estimate,
    SUM(CASE WHEN review_count > 0 THEN 1 ELSE 0 END) AS reviewed_orders,
    ROUND(AVG(CASE WHEN review_count > 0 THEN avg_review_score END), 2) AS avg_review_score
FROM classified
GROUP BY delivery_group
ORDER BY delivery_group;

-- 评分分布：只统计已交付且有评价的订单，避免把未评价订单当作低分
SELECT
    avg_review_score,
    COUNT(*) AS orders,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS order_percentage
FROM view_order_analysis
WHERE order_status = 'delivered'
  AND review_count > 0
GROUP BY avg_review_score
ORDER BY avg_review_score;
