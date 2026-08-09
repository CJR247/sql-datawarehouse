-- ==========================================
-- SILVER LAYER - DATA TRANSFORMATION
-- ==========================================
-- Cleans, standardizes, validates, and transforms
-- raw Bronze data before loading it into Silver.
--
-- Process:
-- Bronze → Clean & Transform → Silver
-- ==========================================

-- ==========================================
-- CRM CUSTOMER INFORMATION
-- ==========================================
-- Removes duplicates, trims text, and standardizes
-- marital status and gender values.
TRUNCATE TABLE silver.crm_cust_info;
INSERT INTO silver.crm_cust_info(cst_id,cst_key,cst_firstname,cst_lastname,cst_marital_status,cst_gndr,cst_create_date)

SELECT 
cst_id,
cst_key,
TRIM(cst_firstname) AS cst_firstname,
TRIM(cst_lastname) AS cst_lastname,
CASE WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
	WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
	ELSE 'Unknown'
	END AS cst_marital_status,
CASE WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
	WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
	ELSE 'Unknown'
	END AS cst_gndr,
cst_create_date
FROM (
SELECT 
*,
ROW_NUMBER() OVER(PARTITION BY cst_id ORDER BY cst_create_date DESC) AS rn
FROM bronze.crm_cust_info
)
WHERE rn=1  OR cst_id IS NOT NULL ;



-- ==========================================
-- CRM PRODUCT INFORMATION
-- ==========================================
-- Standardizes product keys, category IDs, product lines,
-- costs, and derives product end dates.
TRUNCATE TABLE silver.crm_prd_info;
INSERT INTO silver.crm_prd_info(prd_id,prd_key,cat_id,prd_nm,prd_cost,prd_line,prd_start_dt,prd_end_dt)
SELECT 
prd_id,
SUBSTRING(prd_key,7,LENGTH(prd_key)) AS prd_key,
REPLACE(LEFT(prd_key,5),'-','_') AS cat_id,
prd_nm,
COALESCE(prd_cost,0) AS prd_cost,
CASE 
	WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
	WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
	WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'Other Sales'
	WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
	ELSE 'Unknown'
	END AS prd_line,
prd_start_dt,
LEAD(prd_start_dt) OVER(PARTITION BY prd_key ORDER BY prd_start_dt)-1 AS prd_end_dt
FROM bronze.crm_prd_info;

-- ==========================================
-- CRM SALES DETAILS
-- ==========================================
-- Validates dates and corrects invalid price and sales
-- values using quantity and available sales data.
TRUNCATE TABLE silver.crm_sales_details;
INSERT INTO silver.crm_sales_details(sls_ord_num,
    sls_prd_key,
    sls_cust_id ,
    sls_order_dt ,
    sls_ship_dt ,
    sls_due_dt ,
	sls_price ,
	sls_quantity ,
    sls_sales)
SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
	CASE
		WHEN sls_order_dt = 0 OR LENGTH(sls_order_dt::VARCHAR) !=8 THEN NULL
		ELSE sls_order_dt::VARCHAR::DATE
		END AS sls_order_dt,
	CASE
		WHEN sls_ship_dt = 0 OR LENGTH(sls_ship_dt::VARCHAR) !=8 THEN NULL
		ELSE sls_ship_dt::VARCHAR::DATE
		END AS sls_ship_dt,
	CASE
		WHEN sls_due_dt = 0 OR LENGTH(sls_due_dt::VARCHAR) !=8 THEN NULL
		ELSE sls_due_dt::VARCHAR::DATE
		END AS sls_due_dt,
	(CASE 
		WHEN sls_price<=0 OR sls_price IS NULL THEN sls_sales/NULLIF(sls_quantity,0)
		ELSE sls_price END)::NUMERIC AS sls_price,
	sls_quantity,
	(CASE 
		WHEN sls_sales<=0 OR sls_sales IS NULL OR sls_sales!= sls_quantity*ABS(sls_price) THEN sls_quantity*ABS(sls_price)
		ELSE sls_sales END)::NUMERIC AS sls_sales
FROM bronze.crm_sales_details;

-- ==========================================
-- ERP CUSTOMER
-- ==========================================
-- Standardizes customer IDs, validates birth dates,
-- and normalizes gender values.
TRUNCATE TABLE silver.erp_cust_az12;
INSERT INTO silver.erp_cust_az12(cid,bdate,gen)	
SELECT 
	CASE
		WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid,4,LENGTH(cid))
		ELSE cid END AS cid,
	CASE
		WHEN bdate > CURRENT_DATE THEN NULL
		ELSE bdate
		END AS bdate, 
	CASE
		WHEN UPPER(TRIM(gen)) IS NULL OR UPPER(TRIM(gen)) = '' THEN 'Unknown'
		WHEN UPPER(TRIM(gen)) IN ('M','MALE') THEN 'Male'
		WHEN UPPER(TRIM(gen)) IN ('F','FEMALE' )THEN 'Female'
		ELSE UPPER(TRIM(gen)) END
FROM bronze.erp_cust_az12;




-- ==========================================
-- ERP LOCATION
-- ==========================================
-- Standardizes customer IDs and country names.

TRUNCATE TABLE silver.erp_loc_a101;
INSERT INTO silver.erp_loc_a101(cid,cntry)
SELECT 
	REPLACE(cid,'-',''),
	CASE
		WHEN UPPER(TRIM(cntry)) IN ('US','USA','UNITED STATES') THEN 'United States'
		WHEN UPPER(TRIM(cntry)) IN ('GERMANY','DE') THEN 'Germany'
		WHEN UPPER(TRIM(cntry)) ='' OR cntry IS NULL THEN 'Unknown'
		ELSE TRIM(cntry) END AS cntry
FROM bronze.erp_loc_a101;

-- ==========================================
-- ERP PRODUCT CATEGORY
-- ==========================================
-- Loads product category information into the Silver layer.
TRUNCATE TABLE silver.erp_px_cat_g1v2;
INSERT INTO silver.erp_px_cat_g1v2(	cat_id,cat,subcat,maintenance)
SELECT 
	cat_id,
	cat,
	subcat,
	maintenance
FROM bronze.erp_px_cat_g1v2;

