USE Voltkart;
SELECT customer_id, customer_name, signup_date
FROM dim_customer cus
WHERE NOT EXISTS (
	SELECT 1 
	FROM fact_orders fo
	WHERE fo.customer_id = cus.customer_id
)