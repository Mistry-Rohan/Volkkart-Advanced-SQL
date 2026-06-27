USE Voltkart;
WITH customer_order_months AS (
SELECT customer_id,
        DATEDIFF(MONTH, 0, order_date) AS order_month_number
FROM dbo.fact_orders
WHERE order_status = 'Completed'
GROUP BY customer_id, DATEDIFF(MONTH, 0, order_date)
),

numbered_months AS (
SELECT
    customer_id, order_month_number,
    ROW_NUMBER() OVER ( PARTITION BY customer_id ORDER BY order_month_number) AS month_sequence_number
FROM customer_order_months
),

streak_groups AS (
SELECT customer_id, order_month_number,
    (order_month_number - month_sequence_number) AS streak_group
FROM numbered_months
),

customer_streaks AS (
SELECT
    customer_id, streak_group, COUNT(*) AS streak_months
FROM streak_groups
GROUP BY
    customer_id, streak_group
),

longest_customer_streak AS (
SELECT customer_id, MAX(streak_months) AS longest_streak_months
FROM customer_streaks
GROUP BY customer_id
)

SELECT c.customer_id, c.customer_name,
    COALESCE(lcs.longest_streak_months, 0) AS longest_streak_months
FROM dbo.dim_customer c
LEFT JOIN longest_customer_streak lcs
    ON c.customer_id = lcs.customer_id
ORDER BY longest_streak_months DESC;