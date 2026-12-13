/* Diagnóstico de nulos de todas as colunas:
   Cruza o catálogo de metadados (information_schema.columns) com as estatísticas 
   do PostgreSQL (pg_stats) via LEFT JOIN para calcular o % de ausência de dados, 
   garantindo a identificação inclusive de colunas 100% vazias omitidas nas estatísticas. */
SELECT 
    c.column_name,
    c.data_type,
    COALESCE(ROUND((s.null_frac * 100)::numeric, 2), 100.00) AS pct_nulos
FROM information_schema.columns c
LEFT JOIN pg_stats s 
    ON c.table_schema = s.schemaname 
    AND c.table_name = s.tablename 
    AND c.column_name = s.attname
WHERE c.table_name = 'superstore_sales'
	AND c.table_schema = 'SuperStore'
ORDER BY pct_nulos DESC, c.ordinal_position;


-- Diagnóstico de duplicidade
WITH normalized_keys AS (
    SELECT 
        TRIM(UPPER("Order ID")) AS order_id,
        TRIM(UPPER("Product ID")) AS product_id,
        "Sales" AS sales,
        "Quantity" AS quantity,
        "Discount" AS discount,
        "Profit" AS profit,
        COUNT(*) OVER(
            PARTITION BY TRIM(UPPER("Order ID")), TRIM(UPPER("Product ID"))
        ) AS amount_pair_key
    FROM superstore_sales
)

SELECT *
FROM normalized_keys
WHERE amount_pair_key > 1
ORDER BY order_id, product_id;