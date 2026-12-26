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
	),
	
	-- CTE auxiliar para obter o valor da venda do pedido e o lucro do pedido
	customer_orders_agg AS (
	    SELECT 
	        customer_id,
	        order_id,
	        order_date,
	        SUM(sales) AS order_sales,
	        SUM(profit) AS order_profit
	    FROM item_metrics
	    GROUP BY customer_id, order_id, order_date
	),
	
	/* Cálculos relacionados ao histórico do cliente:
	   - dias desde a última comprar — usando a janela de clientes 
	  ordenados pela data do pedido
	   - variação da margem de lucro obtido com o pedido do cliente 
	  em relação ao último pedido do cliente  
	 */
	customer_evolution AS (
		SELECT 
			customer_id,
			order_id,
			order_date,
			order_date - LAG(order_date) OVER customer_by_order_date AS days_since_last_order,
			ROUND(
				(order_profit / NULLIF(order_sales, 0)) - 
				(LAG(order_profit) OVER customer_by_order_date / 
			 	NULLIF(LAG(order_sales) OVER customer_by_order_date, 0)), 
				4
			) AS customer_margin_variation
		FROM customer_orders_agg
		WINDOW customer_by_order_date AS (PARTITION BY customer_id ORDER BY order_date, order_id)			
	)
	
SELECT 
	ce.customer_id,
	ce.order_id,
	ce.order_date,
	ce.days_since_last_order,
	ce.customer_margin_variation
FROM customer_evolution ce
ORDER BY customer_id, order_date
LIMIT 100;