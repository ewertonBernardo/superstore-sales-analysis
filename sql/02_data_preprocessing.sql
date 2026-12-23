WITH 
	/* limpeza, tipagem e padronização dos nomes de atributos:
	   - remoção de espaços e uso de letras maiúsculas nos IDs
	   - remoção de espaços e uso de iniciais maiúsculas nos atributos
	  textuais, exceto nos produtos para não alterar nomes como,
	  por exemplo, 'USB'.
	   - tipagem dos atributos de data
	   - tipagem dos atributos numéricos conforme os tamanhos necessários
	  para a base de dados
	 */
	cleaned_data AS (
		SELECT DISTINCT
			TRIM(UPPER("Order ID")) AS order_id,
			CAST("Order Date" AS DATE) AS order_date,
			CAST("Ship Date" AS DATE) AS ship_date,
			INITCAP(TRIM("Ship Mode")) AS ship_mode,
			TRIM(UPPER("Customer ID")) AS customer_id,
			INITCAP(TRIM("Customer Name")) AS customer_name,
			INITCAP(TRIM("Segment")) AS segment,
			INITCAP(TRIM("City")) AS city,
			INITCAP(TRIM("State")) AS state,
			INITCAP(TRIM("Region")) AS region,
			TRIM(UPPER("Product ID")) AS product_id,
			INITCAP(TRIM("Category")) AS category,
			INITCAP(TRIM("Sub-Category")) AS sub_category,
			TRIM("Product Name") AS product_name,
			CAST("Sales" AS NUMERIC(10,2)) AS sales,
			CAST("Quantity" AS INTEGER) AS quantity,
			CAST("Discount" AS NUMERIC(4,2)) AS discount,
			CAST("Profit" AS NUMERIC(10,2)) AS profit
		FROM superstore_sales
	),
	
	/* Métricas associadas aos itens do pedido:
	   - tempo da entrega
	   - quantidade de desconto
	   - status de lucro da venda do item — indica se houve
	  lucro, prejuízo ou nenhum dos dois
	   - margem de lucro do item em determinado pedido em
	   relação ao faturamento do item (e não do custo do produto)
	 */
	item_metrics AS (
    	SELECT 
	        *,
	        (ship_date - order_date) AS shipping_days,
	        ROUND(sales * discount / NULLIF(1 - discount, 0), 2) AS discount_amount,
	        CASE 
	            WHEN profit < 0 THEN 'Loss'
	            WHEN profit > 0 THEN 'Profit'
	            ELSE 'Neutral'
	        END AS product_profit_status,
	        -- Margem padronizada em decimal (ex: 0.1550 = 15.5%)
	        ROUND(profit / NULLIF(sales, 0), 4) AS product_profit_margin
	    FROM cleaned_data
)

SELECT
	order_id,
	ship_mode,
	shipping_days,
	product_name,
	quantity,
	sales,
	discount,
	discount_amount,
	profit,
	product_profit_status,
	product_profit_margin
FROM item_metrics
ORDER BY product_name
LIMIT 20;