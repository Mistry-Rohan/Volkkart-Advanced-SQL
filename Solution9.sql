USE Voltkart;
MERGE INTO dim_product AS tgt
USING cdc_product_changes as src
	ON tgt.product_id = src.product_id

--WHEN operation is 'D' (DELETE)
WHEN MATCHED AND src.operation = 'D'
THEN DELETE

--WHEN operation is 'U' (UPDATE)
WHEN MATCHED AND src.operation = 'U' AND (
	ISNULL(tgt.unit_price, '') <> ISNULL(src.unit_price, '')
	OR ISNULL(tgt.unit_cost, '') <> ISNULL(src.unit_cost, '')
	)
THEN UPDATE SET 
	tgt.unit_price = src.unit_price,
	tgt.unit_cost = src.unit_cost

--WHEN operation is 'I' (INSERT)
WHEN NOT MATCHED BY TARGET AND src.operation = 'I' 
THEN 
INSERT (product_id, product_name, category_id, unit_price, unit_cost, launch_date)
VALUES (src.product_id, src.product_name, src.category_id, src.unit_price, src.unit_cost, src.launch_date);

--THERE were 400 products in the dim_product table before. After the upsert query, it is now 405 (20 updates, 10 inserts, 5 deletes). The columns there were affected can be found with below query
--Verification Query
SELECT  prd.product_id as dim_product_id, prd.product_name as dim_product_name, prd.unit_price as dim_unit_price, prd.unit_cost as dim_unit_cost, cdc.operation as cdc_operation, cdc.product_id as cdc_product_id, cdc.unit_price as cdc_unit_price, cdc.unit_cost as cdc_unit_cost
FROM dim_product prd
RIGHT JOIN cdc_product_changes cdc
	ON prd.product_id = cdc.product_id
