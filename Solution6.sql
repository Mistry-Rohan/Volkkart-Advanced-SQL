USE Voltkart;
WITH recursive_categories AS (
SELECT category_id, category_name, 1 as depth_level, CAST('Computers' AS nvarchar(50)) as category_path
FROM dim_category
WHERE category_id = 102

UNION ALL

SELECT dcat.category_id, dcat.category_name, rcat.depth_level + 1 AS depth_level, CAST(CONCAT(rcat.category_path, ' --> ',  dcat.category_name) AS nvarchar(50)) as category_path
FROM dim_category dcat
JOIN recursive_categories rcat
	ON dcat.parent_category_id = rcat.category_id
)

SELECT category_id, category_name, depth_level, category_path
FROM recursive_categories
ORDER BY category_id