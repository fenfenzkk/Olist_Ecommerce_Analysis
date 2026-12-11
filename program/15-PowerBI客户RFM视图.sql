-- 为 Power BI 提供客户粒度的 RFM 明细，不需要从 Workbench 下载 9 万多行
-- 快照日 = 已交付订单中最晚购买时间的次日
CREATE OR REPLACE VIEW view_customer_rfm AS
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
