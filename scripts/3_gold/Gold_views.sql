-- ==========================================
-- GOLD LAYER - DATA MODEL
-- ==========================================
-- Creates business-ready dimension and fact views
-- from the cleaned Silver layer for reporting and analytics.
--
-- Model:
-- Silver → Gold Star Schema → Power BI
-- ==========================================

DROP VIEW IF EXISTS gold.vw_fact_sales;
DROP VIEW IF EXISTS gold.vw_dim_customers;
DROP VIEW IF EXISTS gold.vw_dim_products;


-- ==========================================
-- CUSTOMER DIMENSION
-- ==========================================
-- Combines CRM and ERP customer data into a
-- single business-ready customer dimension.
CREATE VIEW gold.vw_dim_customers AS
SELECT
	ROW_NUMBER() OVER(ORDER BY cst_id) AS customer_key,
	ci.cst_id AS customer_id,
	ci.cst_key AS customer_number,
	ci.cst_firstname AS first_name,
	ci.cst_lastname AS last_name,
	ci.cst_marital_status AS marital_status,
	CASE WHEN ci.cst_gndr != 'Unknown' THEN ci.cst_gndr
	ELSE COALESCE(ca.gen,'Unknown')
	END AS gender,
	ca.bdate AS birth_date,
	cl.cntry AS country,
	ci.cst_create_date AS create_date
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca
ON		ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 cl
ON		ci.cst_key = cl.cid;




-- ==========================================
-- PRODUCT DIMENSION
-- ==========================================
-- Combines CRM product data with ERP category
-- information and keeps the current product records.
CREATE VIEW gold.vw_dim_products AS
SELECT 
	ROW_NUMBER() OVER(ORDER BY pi.prd_start_dt, pi.prd_id) AS product_key,
	pi.prd_id AS product_id,
	pi.prd_key AS product_number,
	pi.prd_nm AS product_name,
	pi.cat_id AS category_id,
	pc.cat AS category,
	pc.subcat AS subcategory,
	pc.maintenance,
	pi.prd_cost AS cost,
	pi.prd_line AS product_line,
	pi.prd_start_dt AS start_date
FROM silver.crm_prd_info pi
LEFT JOIN silver.erp_px_cat_g1v2 pc
ON		pi.cat_id = pc.cat_id
WHERE prd_end_dt IS NULL;

-- ==========================================
-- SALES FACT
-- ==========================================
-- Creates the sales fact table by connecting
-- sales transactions with customer and product dimensions.
CREATE VIEW gold.vw_fact_sales AS
SELECT
	sd.sls_ord_num AS order_number,
	p.product_key,
	c.customer_key,
	sd.sls_order_dt AS order_date,
	sd.sls_ship_dt AS shipping_date,
	sd.sls_due_dt AS due_date,
	sd.sls_price AS price,
	sd.sls_quantity AS quantity,
	sd.sls_sales AS sales_amount
FROM silver.crm_sales_details sd
LEFT JOIN gold.vw_dim_products p
ON sd.sls_prd_key = p.product_number
LEFT JOIN gold.vw_dim_customers c
ON sd.sls_cust_id = c.customer_id;







