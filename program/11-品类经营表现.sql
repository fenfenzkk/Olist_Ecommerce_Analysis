-- 品类经营表现：仅统计已交付订单；商品金额不含运费
SELECT
    COALESCE(
        NULLIF(t.product_category_name_english, ''),
        NULLIF(p.product_category_name, ''),
        'unknown'
    ) AS product_category,
    COUNT(DISTINCT oi.order_id) AS delivered_orders,
    COUNT(*) AS delivered_order_items,
    ROUND(SUM(CAST(NULLIF(oi.price, '') AS DECIMAL(12,2))), 2) AS delivered_gmv,
    ROUND(SUM(CAST(NULLIF(oi.freight_value, '') AS DECIMAL(12,2))), 2) AS freight_amount,
    ROUND(
        SUM(CAST(NULLIF(oi.price, '') AS DECIMAL(12,2)))
        / NULLIF(COUNT(DISTINCT oi.order_id), 0),
        2
    ) AS category_gmv_per_order
FROM raw_order_items oi
JOIN raw_orders o
  ON o.order_id = oi.order_id
LEFT JOIN raw_products p
  ON p.product_id = oi.product_id
LEFT JOIN raw_category_translation t
  ON t.product_category_name = p.product_category_name
WHERE o.order_status = 'delivered'
GROUP BY COALESCE(
    NULLIF(t.product_category_name_english, ''),
    NULLIF(p.product_category_name, ''),
    'unknown'
)
ORDER BY delivered_gmv DESC;
