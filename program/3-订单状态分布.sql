SELECT
    order_status,
    COUNT(*) AS order_count,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM view_order_analysis),
        2
    ) AS order_percentage

FROM view_order_analysis

GROUP BY order_status

ORDER BY order_count DESC;