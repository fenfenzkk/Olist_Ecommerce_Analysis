SELECT
    YEAR(purchase_time) AS order_year,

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
    ) AS annual_gmv,

    ROUND(
        SUM(CASE
            WHEN order_status = 'delivered'
            THEN product_amount ELSE 0
        END) /
        NULLIF(SUM(CASE
            WHEN order_status = 'delivered'
            THEN 1 ELSE 0
        END), 0), 2
    ) AS annual_aov,

    ROUND(
        SUM(CASE
            WHEN order_status = 'delivered'
            THEN 1 ELSE 0
        END) * 100.0 / COUNT(*), 2
    ) AS delivery_rate

FROM view_order_analysis

GROUP BY YEAR(purchase_time)
ORDER BY order_year;