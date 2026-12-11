SELECT
    DATE_FORMAT(purchase_time, '%Y-%m') AS order_month,

    COUNT(*) AS total_orders,

    SUM(
        CASE WHEN order_status = 'delivered'
        THEN 1 ELSE 0 END
    ) AS delivered_orders,

    ROUND(
        SUM(CASE
            WHEN order_status = 'delivered'
            THEN product_amount ELSE 0
        END), 2
    ) AS monthly_gmv,

    ROUND(
        SUM(CASE
            WHEN order_status = 'delivered'
            THEN product_amount ELSE 0
        END) /
        NULLIF(SUM(CASE
            WHEN order_status = 'delivered'
            THEN 1 ELSE 0
        END), 0), 2
    ) AS monthly_aov,

    ROUND(
        SUM(CASE
            WHEN order_status = 'delivered'
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS delivery_rate

FROM view_order_analysis

WHERE purchase_time >= '2017-01-01'
  AND purchase_time < '2018-09-01'

GROUP BY DATE_FORMAT(purchase_time, '%Y-%m')
ORDER BY order_month;