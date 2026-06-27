USE Voltkart;
SELECT TOP 20 fo.order_id, fo.order_date, cus.customer_name, emp.employee_name, fo.order_total 
FROM fact_orders fo
JOIN dim_customer cus 
	ON fo.customer_id = cus.customer_id
JOIN dim_employee emp
	ON fo.sales_rep_id = emp.employee_id
WHERE fo.order_status = 'Completed'
ORDER BY fo.order_total DESC