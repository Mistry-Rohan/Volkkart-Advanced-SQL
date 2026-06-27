USE Voltkart;
WITH CTE AS (
SELECT ctgr.category_name, prd.product_name, SUM(fo.order_total) as total_revenue
FROM fact_orders fo
JOIN fact_order_items ordit
	ON fo.order_id = ordit.order_id
JOIN dim_product prd
	ON ordit.product_id = prd.product_id
JOIN dim_category ctgr
	ON prd.category_id = ctgr.category_id
WHERE fo.order_status = 'Completed'
GROUP BY ctgr.category_name, prd.product_name
),
CTE2 as (
SELECT *,
ROW_NUMBER() OVER (PARTITION BY category_name ORDER BY total_revenue DESC) as revenue_rank
FROM CTE)
SELECT * 
FROM CTE2
WHERE revenue_rank <=3
ORDER BY category_name, revenue_rank ASC

