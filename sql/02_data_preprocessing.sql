WITH 
	/* limpeza, tipagem e padronização dos nomes de atributos:
	   - remoção de espaços e uso de letras maiúsculas nos IDs
	   - remoção de espaços e uso de iniciais maiúsculas nos atributos
	  textuais, exceto nos produtos para não alterar nomes como,
	  por exemplo, 'USB'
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
	
	
	/* Adição das colunas 19 e 20:
	   - status do lucro do produto (19) para indicar se
	  a venda dele foi lucrativa ou se houve prejuízo
	   - margem de lucro do produto (20) em relação ao 
	  valor recebido pela sua venda
	*/
	product_status_profit_margin AS (
		SELECT 
			*,
			CASE 
				WHEN profit < 0 THEN 'Loss'
				WHEN profit > 0 THEN 'Profit'
				ELSE 'Neutral'
			END AS product_profit_status,
			ROUND((profit / sales) * 100, 1) AS product_profit_margin				
		FROM cleaned_data
	)
	
SELECT 
	product_name,
	product_profit_status,
	product_profit_margin
FROM product_status_profit_margin
LIMIT 20;