-- 为 Power BI Cohort 热力图生成 cohort × 可观察购买月份的完整矩阵
-- 已观察但无人复购的月份显示 0；数据末尾之后的未来月份不生成
CREATE OR REPLACE VIEW view_customer_cohort_retention AS
WITH delivered_orders AS (
    SELECT DISTINCT
        customer_unique_id,
        order_id,
        DATE_FORMAT(purchase_time, '%Y-%m-01') AS order_month
    FROM view_order_analysis
    WHERE order_status = 'delivered'
      AND customer_unique_id IS NOT NULL
      AND purchase_time IS NOT NULL
),
customer_cohort AS (
    SELECT
        customer_unique_id,
        MIN(order_month) AS cohort_month
    FROM delivered_orders
    GROUP BY customer_unique_id
),
cohort_sizes AS (
    SELECT cohort_month, COUNT(*) AS cohort_customers
    FROM customer_cohort
    GROUP BY cohort_month
),
activity_months AS (
    SELECT DISTINCT order_month
    FROM delivered_orders
),
cohort_calendar AS (
    SELECT
        c.cohort_month,
        a.order_month,
        PERIOD_DIFF(
            DATE_FORMAT(STR_TO_DATE(a.order_month, '%Y-%m-%d'), '%Y%m'),
            DATE_FORMAT(STR_TO_DATE(c.cohort_month, '%Y-%m-%d'), '%Y%m')
        ) AS month_number,
        s.cohort_customers
    FROM (SELECT DISTINCT cohort_month FROM customer_cohort) c
    JOIN activity_months a
      ON a.order_month >= c.cohort_month
    JOIN cohort_sizes s
      ON s.cohort_month = c.cohort_month
),
cohort_activity AS (
    SELECT
        cc.cohort_month,
        cc.order_month,
        cc.month_number,
        cc.cohort_customers,
        COUNT(DISTINCT d.customer_unique_id) AS active_customers
    FROM cohort_calendar cc
    LEFT JOIN customer_cohort c
      ON c.cohort_month = cc.cohort_month
    LEFT JOIN delivered_orders d
      ON d.customer_unique_id = c.customer_unique_id
     AND d.order_month = cc.order_month
    GROUP BY
        cc.cohort_month,
        cc.order_month,
        cc.month_number,
        cc.cohort_customers
)
SELECT
    cohort_month,
    order_month,
    month_number,
    cohort_customers,
    active_customers,
    ROUND(active_customers * 100.0 / cohort_customers, 2) AS retention_rate
FROM cohort_activity;
