-- Cohort 定义：客户首笔已交付订单所在月份
-- 留存定义：该 cohort 客户在后续月份有已交付订单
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
cohort_activity AS (
    SELECT
        c.cohort_month,
        d.order_month,
        PERIOD_DIFF(
            DATE_FORMAT(STR_TO_DATE(d.order_month, '%Y-%m-%d'), '%Y%m'),
            DATE_FORMAT(STR_TO_DATE(c.cohort_month, '%Y-%m-%d'), '%Y%m')
        ) AS month_number,
        COUNT(DISTINCT d.customer_unique_id) AS active_customers
    FROM delivered_orders d
    JOIN customer_cohort c
      ON d.customer_unique_id = c.customer_unique_id
    GROUP BY c.cohort_month, d.order_month, month_number
),
cohort_sizes AS (
    SELECT cohort_month, COUNT(*) AS cohort_customers
    FROM customer_cohort
    GROUP BY cohort_month
)
SELECT
    a.cohort_month,
    a.order_month,
    a.month_number,
    s.cohort_customers,
    a.active_customers,
    ROUND(a.active_customers * 100.0 / s.cohort_customers, 2) AS retention_rate
FROM cohort_activity a
JOIN cohort_sizes s
  ON a.cohort_month = s.cohort_month
ORDER BY a.cohort_month, a.month_number;
