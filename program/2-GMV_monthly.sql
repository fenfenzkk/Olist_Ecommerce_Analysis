SELECT
    DATE_FORMAT(purchase_time, '%Y-%m') AS order_month,

    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN order_status = 'delivered' THEN 1
            ELSE 0
        END
    ) AS delivered_orders,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'delivered'
                THEN product_amount
                ELSE 0
            END
        ), 2
    ) AS monthly_gmv,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'delivered'
                THEN freight_amount
                ELSE 0
            END
        ), 2
    ) AS monthly_freight

FROM view_order_analysis

GROUP BY DATE_FORMAT(purchase_time, '%Y-%m')

ORDER BY order_month;