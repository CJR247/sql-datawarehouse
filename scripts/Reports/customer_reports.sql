--report
CREATE VIEW gold.vw_customer_info_report AS
WITH cte_base_query AS(
SELECT
	s.order_number,
	s.order_date,
	s.product_key,
	s.quantity,
	s.sales_amount,
	c.customer_key,
	c.customer_number,
	c.first_name ||' '||c.last_name AS customer_name,
	c.gender AS customer_gender,
	EXTRACT(YEAR FROM (AGE(c.birth_date))) AS customer_age
FROM gold.vw_fact_sales s
LEFT JOIN gold.vw_dim_customers c
	ON s.customer_key = c.customer_key
WHERE s.order_date IS NOT NULL
),
cte_aggregated_customer_info AS(
SELECT 
	customer_key,
	customer_number,
	customer_name,
	customer_gender,
	customer_age,
	MAX(order_date) AS last_order_date,
	COUNT(DISTINCT(order_number)) AS total_orders,
	SUM(sales_amount) AS total_sales,
	SUM(quantity) AS total_quantity_purchased,
	COUNT(DISTINCT(product_key)) AS total_products,
	EXTRACT(YEAR FROM (AGE(MAX(order_date),MIN(order_date))))*12+
	EXTRACT(MONTH FROM (AGE(MAX(order_date),MIN(order_date)))) AS life_span_months
FROM cte_base_query
GROUP BY 1,2,3,4,5
)
SELECT 
	*,
	CASE
		WHEN life_span_months>=12 AND total_sales>5000 THEN 'VIP'
		WHEN life_span_months>=12 AND total_sales<=5000 THEN 'Regular'
		ELSE 'New'
		END AS customer_category,
	CASE
		WHEN customer_age<=24 AND customer_age>=18 THEN 'Gen Z'
		WHEN customer_age<=34 AND customer_age>=25 THEN 'Young Adult'
		WHEN customer_age<=44 AND customer_age>=35 THEN 'Adult'
		WHEN customer_age<=54 AND customer_age>=45 THEN 'Middle Aged'
		WHEN customer_age<=64 AND customer_age>=55 THEN 'Senior'
		ELSE 'Elderly'
		END AS age_group,
	ROUND(total_sales/total_orders,2) AS  avg_order_value,
	CASE 
		WHEN life_span_months<=0 THEN total_sales*1.0
		ELSE ROUND(total_sales/life_span_months,2)END AS avg_monthly_spent,
	EXTRACT(YEAR FROM (AGE(CURRENT_DATE,last_order_date)))*12 +
	EXTRACT(MONTH FROM (AGE(CURRENT_DATE,last_order_date))) AS order_recency
FROM cte_aggregated_customer_info

SELECT * FROM gold.vw_customer_info_report

SELECT
	age_group,
	SUM(total_sales) total_sales,
	COUNT(*) total_customers
FROM gold.vw_customer_info_report
GROUP BY age_group