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
	),
	
	/* Adição das colunas 21 e 22:
	   - valor total do pedido (21)
	   - lucro total do pedido (22)	 
	 */
	total_sales_profit_orders AS (
		SELECT *,	
			SUM(sales) OVER (PARTITION BY order_id) AS total_order_sales,
			SUM(profit) OVER (PARTITION	BY order_id) AS total_order_profit
		FROM product_status_profit_margin
			
	),
	
	-- rank dos pedidos classificados cronologicamente  
	ranked_orders AS (
		SELECT
			*,
			DENSE_RANK() OVER (
				ORDER BY order_date, order_id
			) AS rank_order
		FROM total_sales_profit_orders
	),
	
	/* Adição das colunas com o valor da venda do pedido anterior (23)
	  e do lucro do pedido anterior (24)	 
	 */	  
	previous_orders AS (
		SELECT 
			*,
			LAST_VALUE(total_order_sales) OVER (
				ORDER BY rank_order
				RANGE BETWEEN 1 PRECEDING AND 1 PRECEDING
			) AS sales_previous_order,
			LAST_VALUE(total_order_profit) OVER (
				ORDER BY rank_order
				RANGE BETWEEN 1 PRECEDING AND 1 PRECEDING
			) AS profit_previous_order
		FROM ranked_orders
	),
	
	/* Adição da coluna com a variação da margem de lucro (25) 
	  entre o pedido atual e o pedido anterior
	   Obs: Na base de dados não há valores de vendas iguais a zero,
	  por isso não foi feito tratamento da divisão.
	 */
	margin_profit_variation AS (
		SELECT 
			*,
			ROUND(
				(total_order_profit / total_order_sales) -
				(profit_previous_order / sales_previous_order),
				2) AS profit_variation
		FROM previous_orders
	)
	
SELECT
	order_id,
	order_date,
	total_order_sales,
	total_order_profit,
	profit_variation
FROM margin_profit_variation
LIMIT 50;