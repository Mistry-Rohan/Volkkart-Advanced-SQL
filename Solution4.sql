USE Voltkart;
WITH monthly_orders AS (
SELECT
    DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1) AS order_month,
    SUM(order_total) AS monthly_revenue
FROM fact_orders
WHERE order_status = 'Completed'
GROUP BY
    DATEFROMPARTS(YEAR(order_date), MONTH(order_date), 1)
),
monthly_with_lag AS (
SELECT
    order_month,
    monthly_revenue,
    SUM(monthly_revenue) OVER (ORDER BY order_month
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS running_total,

    LAG(monthly_revenue) OVER (ORDER BY order_month) AS previous_month_total
    FROM monthly_orders
)
SELECT
    FORMAT(order_month, 'yyyy-MM') AS order_month,
    monthly_revenue,
    running_total,
    CASE
        WHEN previous_month_total IS NULL OR previous_month_total = 0 THEN 0
        ELSE
            ROUND(
                ((monthly_revenue - previous_month_total) * 100.0)
                / previous_month_total,
                2
            )
    END AS mom_pct_change
FROM monthly_with_lag
ORDER BY order_month;