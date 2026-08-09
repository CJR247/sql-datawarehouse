CREATE VIEW vw_product_info_report AS
WITH cte_product_info AS(
SELECT
	s.order_number,
	s.customer_key,
	s.order_date,
	s.quantity,
	s.price AS product_price,
	s.sales_amount,
	p.product_name,
	p.product_key,
	p.category_id,
	p.category,
	p.subcategory,
	p.maintenance,
	p.cost AS product_cost,
	p.product_line
FROM gold.vw_dim_products p
LEFT JOIN gold.vw_fact_sales s
	ON s.product_key = p.product_key
),
cte_aggregated_product_info AS(
SELECT
	product_name,
	product_key,
	category_id,
	COALESCE(category,'Unknown') AS category,
	subcategory,
	maintenance,
	product_cost,
	product_line,
	MAX(product_price) AS product_price,
	MAX(order_date) AS last_order_date,
	COUNT(DISTINCT(order_number)) AS total_orders,
	COUNT(DISTINCT(customer_key)) AS total_customers,
	COALESCE(SUM(quantity),0) AS quantity,
	COALESCE(SUM(sales_amount),0) AS total_sales,
	COALESCE(EXTRACT(YEAR FROM (AGE(MAX(order_date),MIN(order_date))))*12 +
	EXTRACT(MONTH FROM (AGE(MAX(order_date),MIN(order_date)))),0) AS life_span_months
FROM cte_product_info
GROUP BY 1,2,3,4,5,6,7,8
),
cutoff AS(
SELECT
	PERCENTILE_CONT(0.33) WITHIN GROUP(ORDER BY total_sales) AS p33,
	PERCENTILE_CONT(0.66) WITHIN GROUP(ORDER BY total_sales) AS p66
FROM cte_aggregated_product_info
WHERE total_sales>0
)
SELECT
	product_name,
	product_key,
	category_id,
	category,
	subcategory,
	maintenance,
	product_cost,
	product_line,
	product_price,
	last_order_date,
	total_orders,
	total_customers,
	quantity,
	total_sales,
	life_span_months,
	CASE 
		WHEN total_sales = 0 THEN 'No Sale'
		WHEN total_sales<=c.p33 THEN 'Low Performer'
		WHEN total_sales<=c.p66 THEN 'Mid Performer'
		ELSE 'High_performer'
		END  AS product_performance,
	EXTRACT(YEAR FROM (AGE (CURRENT_DATE,last_order_date)))*12+
	EXTRACT(MONTH FROM (AGE(CURRENT_DATE,last_order_date))) AS recency,
	CASE WHEN total_orders = 0 THEN total_sales*1.0
		ELSE ROUND(total_sales/total_orders,2)
		END AS AOR,
	CASE
		WHEN life_span_months = 0 THEN total_sales*1.0
		ELSE ROUND(total_sales/life_span_months,2)
		END AS amr
FROM cte_aggregated_product_info a
CROSS JOIN cutoff c

SELECT * FROM vw_product_info_report

SELECT
	category,
	SUM(total_sales) AS total_sales,
	SUM(quantity) AS total_quantity,
	SUM(total_orders) AS total_orders,
	ROUND(AVG(product_price),2) AS avg_product_price
FROM vw_product_info_report
GROUP BY category



