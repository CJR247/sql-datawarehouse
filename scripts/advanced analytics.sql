-- ==========================================
-- GOLD LAYER - ANALYTICS & REPORTING
-- ==========================================
-- Business analysis queries built on the Gold layer
-- to identify sales, product, and customer insights.
--
-- Focus Areas:
-- Sales Performance | Product Analysis | Customer Analysis
-- ==========================================

-- ==========================================
-- REVENUE BY YEAR
-- ==========================================
-- Calculates total revenue generated for each year.

SELECT EXTRACT(YEAR FROM order_date) AS sales_year,SUM(sales_amount) FROM gold.vw_fact_sales
WHERE EXTRACT(YEAR FROM order_date) IS NOT NULL
GROUP BY sales_year


-- ==========================================
-- AVERAGE PRODUCT COST BY MONTH
-- ==========================================
-- Calculates the average product cost for each month.

SELECT 
	EXTRACT(YEAR FROM order_date) AS sales_year,
	EXTRACT(MONTH FROM order_date) AS sales_month,
	ROUND(AVG(p.cost),2)
FROM gold.vw_fact_sales s
LEFT JOIN gold.vw_dim_products p
	ON s.product_key = p.product_key
WHERE TO_CHAR(order_date, 'yyyy-mm') IS NOT NULL
GROUP BY EXTRACT(YEAR FROM order_date),EXTRACT(MONTH FROM order_date)
ORDER BY EXTRACT(YEAR FROM order_date),EXTRACT(MONTH FROM order_date) ASC

-- ==========================================
-- MONTHLY SALES & RUNNING TOTAL
-- ==========================================
-- Calculates monthly sales and cumulative sales over time.
WITH cte_monthly_sales AS(
SELECT 
	DATE_TRUNC('MONTH',order_date) AS sales_month,
	SUM(sales_amount) AS total_sales,
	AVG(price) AS avg_price
FROM gold.vw_fact_sales
WHERE EXTRACT(YEAR FROM order_date) IS NOT NULL
GROUP BY sales_month
)
SELECT 
	sales_month,
	total_sales,
	SUM(total_sales) OVER(PARTITION BY sales_month ORDER BY sales_month ) AS running_total_sales,
	ROUND(AVG(avg_price) OVER (PARTITION BY sales_month ORDER BY sales_month),2) AS moving_average
FROM cte_monthly_sales

-- ==========================================
-- YEARLY PRODUCT PERFORMANCE
-- ==========================================
-- Compares each product's yearly sales against its
-- average sales and previous year's performance.

WITH cte_yearly_sales AS(
SELECT 
	EXTRACT(YEAR FROM s.order_date) AS order_year,
	p.product_name,
	SUM(s.sales_amount) AS total_sales
FROM gold.vw_fact_sales s
LEFT JOIN gold.vw_dim_products p
	ON s.product_key = p.product_key
WHERE order_date IS NOT NULL
GROUP BY 2,1
)
SELECT
	order_year,
	product_name,
	total_sales,
	ROUND(AVG(total_sales) OVER(PARTITION BY product_name ),2) AS average_sales,
	LAG(total_sales, 1) OVER (PARTITION BY product_name ORDER BY order_year ) AS previous_year_sales,
	total_sales-ROUND(AVG(total_sales) OVER(PARTITION BY product_name ),2) AS sales_avg_difference,
	CASE
		WHEN total_sales-ROUND(AVG(total_sales) OVER(PARTITION BY product_name ),2)>0 THEN 'Above avg'
		WHEN total_sales-ROUND(AVG(total_sales) OVER(PARTITION BY product_name ),2)<0 THEN 'Below avg'
		ELSE 'avg'
		END AS avg_change,
	total_sales - LAG(total_sales, 1) OVER (PARTITION BY product_name ORDER BY order_year ) AS sales_difference,
	CASE
		WHEN total_sales - LAG(total_sales, 1) OVER (PARTITION BY product_name ORDER BY order_year )>0 THEN 'increase'
		WHEN total_sales - LAG(total_sales, 1) OVER (PARTITION BY product_name ORDER BY order_year )<0 THEN 'decrease'
		ELSE 'no change'
		END
FROM cte_yearly_sales

-- ==========================================
-- SALES PROPORTION BY CATEGORY - CTE
-- ==========================================
-- Calculates each product category's contribution
-- to total sales using CTEs.
WITH cte_total_sales AS(
SELECT SUM(sales_amount) AS total_sales FROM gold.vw_fact_sales
),
cte_sales_by_category AS(
SELECT
	p.category,
	SUM(sales_amount) AS sales_amount,
	total_sales AS total_sales
FROM gold.vw_fact_sales s
LEFT JOIN gold.vw_dim_products p
	ON s.product_key = p.product_key
CROSS JOIN cte_total_sales
GROUP BY 1,3
)
SELECT
	category,
	sales_amount,
	ROUND((sales_amount/total_sales)*100,2)||'%' AS sales_percent
FROM cte_sales_by_category


-- ==========================================
-- SALES PROPORTION BY CATEGORY - WINDOW FUNCTION
-- ==========================================
-- Calculates category contribution to total sales
-- using a window function.

WITH cte_category_sales AS(
SELECT
	category,
	SUM(sales_amount) AS sales_amount
FROM gold.vw_fact_sales s
LEFT JOIN gold.vw_dim_products p
	ON s.product_key = p.product_key
GROUP BY 1
)
SELECT
	category,
	sales_amount,
	ROUND((sales_amount/SUM(sales_amount) OVER())*100,2)||'%' AS sales_percentage
FROM cte_category_sales
ORDER BY ROUND((sales_amount/SUM(sales_amount) OVER())*100,2) DESC

-- ==========================================
-- PRODUCT PRICE SEGMENTATION - CUSTOM RANGES
-- ==========================================
-- Segments products into Low, Medium, High, and
-- Luxury price categories using percentile thresholds.

WITH cutoff_cost AS(
SELECT
	PERCENTILE_CONT(0.30) WITHIN GROUP (ORDER BY cost) AS p35,
	PERCENTILE_CONT(0.50) WITHIN GROUP (ORDER BY cost) AS p60,
	PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY cost) AS p75
FROM gold.vw_dim_products	
),
cte_product_segmentation AS(
SELECT
	p.product_name,
	p.cost,
	CASE
		WHEN p.cost<=c.p35 THEN 'Low'
		WHEN p.cost<=c.p60 THEN 'Medium'
		WHEN p.cost<=c.p75 THEN 'High'
		ELSE 'Luxury'
		END AS price_segment,
	CASE
		WHEN p.cost<=c.p35 THEN 1
		WHEN p.cost<=c.p60 THEN 2
		WHEN p.cost<=c.p75 THEN 3
		ELSE 4
	END AS price_segment_rank
FROM gold.vw_dim_products p
CROSS JOIN cutoff_cost c
ORDER BY p.cost
)
SELECT 
	price_segment,
	COUNT(*)
FROM cte_product_segmentation
GROUP BY price_segment_rank,price_segment
ORDER BY price_segment_rank;

-- ==========================================
-- CUSTOMER SEGMENTATION - CUSTOM APPROACH
-- ==========================================
-- Groups customers based on relationship duration
-- and total spending to identify customer types.
WITH cte_customer_tansactions AS(
SELECT
	c.customer_key,
	c.first_name||' '||c.last_name customer_name,
	s.order_date,
	sales_amount
FROM gold.vw_fact_sales s
LEFT JOIN gold.vw_dim_customers c
	ON s.customer_key = c.customer_key
)
,
cte_csutomer_history AS(
SELECT 
	customer_key,
	customer_name,
	EXTRACT(YEAR FROM(AGE(MAX(order_date),MIN(order_date))))*12 +
	EXTRACT(MONTH FROM (AGE(MAX(order_date),MIN(order_date)))) AS difference,
	SUM(sales_amount) AS spend
FROM cte_customer_tansactions
GROUP BY 1,2
)
,
cte_customer_type AS(
SELECT
	customer_key,
	customer_name,
	difference,
	spend,
	CASE
		WHEN difference>=12 AND spend>5000 THEN 'Vip'
		WHEN difference>=12 AND spend <=5000 THEN 'Regular'
		WHEN difference<12 THEN 'New'
		END AS customer_type
FROM cte_csutomer_history
)
SELECT
	customer_type,
	COUNT(customer_key)
FROM cte_customer_type
WHERE customer_type IS NOT NULL
GROUP BY customer_type

-- ==========================================
-- CUSTOMER SEGMENTATION - SIMPLIFIED APPROACH
-- ==========================================
-- Classifies customers using purchase history duration
-- and total spending.
WITH cte_customer_history AS(
SELECT
	c.customer_key,
	SUM(s.sales_amount) AS total_spent,
	MIN(order_date) AS first_order,
	MAX(order_date) AS last_order,
	EXTRACT(YEAR FROM (AGE(MAX(order_date),MIN(order_date))))*12 
	+
	EXTRACT(MONTH FROM(AGE(MAX(order_date),MIN(order_date)))) AS months
FROM  gold.vw_fact_sales s
LEFT JOIN gold.vw_dim_customers c
	ON s.customer_key = c.customer_key
GROUP BY 1
),
cte_customer_type AS(
SELECT
	*,
	CASE
		WHEN months >=12 AND total_spent>5000 THEN 'Vip'
		WHEN months >=12 AND total_spent<=5000 THEN 'regular'
		ELSE 'New'
		END AS customer_type
FROM cte_customer_history
)
SELECT 
	customer_type,
	COUNT(customer_key) AS total_customers
FROM cte_customer_type
GROUP BY 1



