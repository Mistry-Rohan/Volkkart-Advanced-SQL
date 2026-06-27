USE Voltkart;
/*
The execution plan scans fact_orders once to filter 2024 orders and aggregate them by customer_id, then scans fact_orders again inside the subquery to calculate lifetime value. It also scans fact_order_items and joins it with fact_orders using a Hash Match Inner Join on order_id. SQL Server then uses Hash Match Aggregate operators to calculate the order count and lifetime spend, and finally combines both results using a Hash Match Left Outer Join. Based on SET STATISTICS IO, the query performed 446 logical reads on fact_orders and 267 logical reads on fact_order_items, for a total of 713 logical reads.
*/

SELECT o.customer_id, COUNT(*) AS orders_2024, 
	(SELECT SUM(oi.line_amount) 
	FROM fact_order_items oi 
	JOIN fact_orders o2 ON o2.order_id = oi.order_id 
	WHERE o2.customer_id = o.customer_id) AS lifetime_value 
FROM fact_orders o 
WHERE YEAR(o.order_date) = 2024 
GROUP BY o.customer_id;

--Rewritten Query
SELECT customer_id, COUNT(*) as orders_2024, SUM(order_total) as lifetime_value
FROM fact_orders
WHERE order_date >= CAST('2024-01-01' AS DATE) AND 
order_date < CAST('2025-01-01' AS DATE)
GROUP BY customer_id

--CREATE INDEX statement
CREATE NONCLUSTERED INDEX IX_fact_orders_order_date
ON dbo.fact_orders (order_date)
INCLUDE (customer_id, order_total);

DROP INDEX IX_fact_orders_order_date
ON dbo.fact_orders;

/*
After creating the nonclustered index on order_date, SQL Server changed from a table scan to an index seek. Although it still processes the 13,616 rows that match the 2024 date filter, the logical reads on fact_orders dropped from 446 to 59, showing that the index significantly reduced the amount of data pages SQL Server had to read.
*/