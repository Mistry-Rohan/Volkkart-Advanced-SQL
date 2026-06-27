USE Voltkart
DECLARE @before_count INT = (SELECT COUNT(*) FROM fact_orders);

--one MERGE statement to update orders that changed and insert ones that are new.
MERGE INTO dbo.fact_orders as tgt
USING dbo.stg_orders_incr as src
ON tgt.order_id = src.order_id

WHEN MATCHED AND (
	ISNULL(tgt.order_status, '') <> ISNULL(src.order_status, '') 
	OR ISNULL(tgt.order_total, '') <> ISNULL(src.order_total, '')
)
THEN UPDATE SET
	tgt.order_status = src.order_status,
	tgt.order_total = src.order_total

WHEN NOT MATCHED BY TARGET THEN
INSERT (order_id, order_date, customer_id, sales_rep_id, order_status, order_total)
VALUES (src.order_id, src.order_date, src.customer_id, src.sales_rep_id, src.order_status, src.order_total);

--Count of rows BEFORE versus AFTER
SELECT @before_count AS before_count,
       (SELECT COUNT(*) FROM fact_orders) AS after_count

--Sample updated rows
SELECT fo.order_id, fo.order_status, fo.order_total, stgo.order_status, stgo.order_id, stgo.order_status, stgo.order_total 
FROM fact_orders fo 
JOIN stg_orders_incr stgo
	ON fo.order_id = stgo.order_id
WHERE stgo.order_id IN (
SELECT TOP 3 order_id from stg_orders_incr WHERE order_status = 'Completed'
UNION ALL
SELECT TOP 3 order_id from stg_orders_incr WHERE order_status = 'Returned'
UNION ALL
SELECT TOP 3 order_id from stg_orders_incr WHERE order_status = 'Cancelled'
)
