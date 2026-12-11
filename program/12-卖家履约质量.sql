-- 卖家表现：先汇总到 seller-order 粒度，避免同一卖家同一订单多件商品造成订单重复
WITH seller_orders AS (
    SELECT
        seller_id,
        order_id,
        SUM(CAST(NULLIF(price, '') AS DECIMAL(12,2))) AS seller_order_gmv
    FROM raw_order_items
    GROUP BY seller_id, order_id
)
SELECT
    so.seller_id,
    s.seller_state,
    COUNT(*) AS delivered_orders,
    ROUND(SUM(so.seller_order_gmv), 2) AS delivered_gmv,
    SUM(CASE WHEN DATEDIFF(a.delivered_customer_time, a.estimated_delivery_time) > 0 THEN 1 ELSE 0 END) AS late_orders,
    ROUND(
        SUM(CASE WHEN DATEDIFF(a.delivered_customer_time, a.estimated_delivery_time) > 0 THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*),
        2
    ) AS late_delivery_rate,
    ROUND(AVG(CASE WHEN a.review_count > 0 THEN a.avg_review_score END), 2) AS avg_review_score,
    SUM(CASE WHEN a.review_count > 0 THEN 1 ELSE 0 END) AS reviewed_orders
FROM seller_orders so
JOIN view_order_analysis a
  ON a.order_id = so.order_id
LEFT JOIN raw_sellers s
  ON s.seller_id = so.seller_id
WHERE a.order_status = 'delivered'
  AND a.delivered_customer_time IS NOT NULL
  AND a.estimated_delivery_time IS NOT NULL
GROUP BY so.seller_id, s.seller_state
HAVING COUNT(*) >= 50
ORDER BY late_delivery_rate DESC, delivered_orders DESC;
