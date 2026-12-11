-- 客户级 RFM：只使用已交付订单，客户按 customer_unique_id 去重
-- R = 距数据中最近已交付购买日的天数；F = 已交付订单数；M = 已交付商品金额
-- 五分位得分是相对分位，不代表固定业务阈值
WITH delivered_orders AS (
    SELECT DISTINCT
        customer_unique_id,
        order_id,
        purchase_time,
        product_amount
    FROM view_order_analysis
    WHERE order_status = 'delivered'
      AND customer_unique_id IS NOT NULL
      AND purchase_time IS NOT NULL
),
snapshot AS (
    SELECT DATE_ADD(MAX(purchase_time), INTERVAL 1 DAY) AS snapshot_date
    FROM delivered_orders
),
customer_rfm AS (
    SELECT
        d.customer_unique_id,
        DATEDIFF(s.snapshot_date, MAX(d.purchase_time)) AS recency_days,
        COUNT(DISTINCT d.order_id) AS frequency,
        ROUND(SUM(d.product_amount), 2) AS monetary
    FROM delivered_orders d
    CROSS JOIN snapshot s
    GROUP BY d.customer_unique_id, s.snapshot_date
),
scored AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
    FROM customer_rfm
)
SELECT
    customer_unique_id,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    CASE
        WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN '高价值活跃'
        WHEN r_score >= 4 AND f_score >= 3 THEN '近期忠诚'
        WHEN r_score <= 2 AND f_score >= 4 AND m_score >= 4 THEN '高价值待召回'
        WHEN r_score >= 4 AND f_score <= 2 THEN '近期低频'
        WHEN r_score <= 2 AND f_score <= 2 AND m_score <= 2 THEN '低活跃低消费'
        ELSE '中间群体'
    END AS customer_segment
FROM scored;

-- 分群汇总。若要在 Power BI 做客户级筛选，也请导入上面客户级结果。
WITH delivered_orders AS (
    SELECT DISTINCT
        customer_unique_id,
        order_id,
        purchase_time,
        product_amount
    FROM view_order_analysis
    WHERE order_status = 'delivered'
      AND customer_unique_id IS NOT NULL
      AND purchase_time IS NOT NULL
),
snapshot AS (
    SELECT DATE_ADD(MAX(purchase_time), INTERVAL 1 DAY) AS snapshot_date
    FROM delivered_orders
),
customer_rfm AS (
    SELECT
        d.customer_unique_id,
        DATEDIFF(s.snapshot_date, MAX(d.purchase_time)) AS recency_days,
        COUNT(DISTINCT d.order_id) AS frequency,
        SUM(d.product_amount) AS monetary
    FROM delivered_orders d
    CROSS JOIN snapshot s
    GROUP BY d.customer_unique_id, s.snapshot_date
),
scored AS (
    SELECT
        customer_unique_id,
        recency_days,
        frequency,
        monetary,
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency ASC) AS f_score,
        NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
    FROM customer_rfm
),
segmented AS (
    SELECT *,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN '高价值活跃'
            WHEN r_score >= 4 AND f_score >= 3 THEN '近期忠诚'
            WHEN r_score <= 2 AND f_score >= 4 AND m_score >= 4 THEN '高价值待召回'
            WHEN r_score >= 4 AND f_score <= 2 THEN '近期低频'
            WHEN r_score <= 2 AND f_score <= 2 AND m_score <= 2 THEN '低活跃低消费'
            ELSE '中间群体'
        END AS customer_segment
    FROM scored
)
SELECT
    customer_segment,
    COUNT(*) AS customers,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS customer_share,
    ROUND(AVG(frequency), 2) AS avg_delivered_orders,
    ROUND(AVG(monetary), 2) AS avg_delivered_gmv_per_customer,
    ROUND(AVG(recency_days), 1) AS avg_recency_days
FROM segmented
GROUP BY customer_segment
ORDER BY customers DESC;
