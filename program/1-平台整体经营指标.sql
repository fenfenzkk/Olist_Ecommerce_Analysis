SELECT
    COUNT(*) AS total_orders,

    SUM(
        CASE
            WHEN order_status = 'delivered' THEN 1
            ELSE 0
        END
    ) AS delivered_orders,

    SUM(
        CASE
            WHEN order_status = 'canceled' THEN 1
            ELSE 0
        END
    ) AS canceled_orders,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'delivered'
                THEN product_amount
                ELSE 0
            END
        ), 2
    ) AS delivered_gmv,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'delivered'
                THEN freight_amount
                ELSE 0
            END
        ), 2
    ) AS delivered_freight,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'delivered'
                THEN product_amount
                ELSE 0
            END
        ) /
        NULLIF(
            SUM(
                CASE
                    WHEN order_status = 'delivered' THEN 1
                    ELSE 0
                END
            ), 0
        ), 2
    ) AS aov

FROM view_order_analysis;