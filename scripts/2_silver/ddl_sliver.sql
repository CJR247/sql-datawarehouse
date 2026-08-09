-- ==========================================
-- SILVER LAYER - TABLE INITIALIZATION
-- ==========================================
-- Creates the Silver layer tables for cleaned and transformed
-- CRM and ERP data. Existing tables are dropped and recreated
-- so the ETL pipeline can be rerun from scratch.
--
-- Data Flow:
-- Bronze → Silver → Gold → Power BI
-- ==========================================

-- ==========================================
-- DROP EXISTING SCHEMAS
-- ==========================================

CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;


-- ==========================================
-- CRM CUSTOMER INFORMATION
-- ==========================================
DROP TABLE IF EXISTS silver.crm_cust_info CASCADE;
CREATE TABLE silver.crm_cust_info(
    cst_id INT,
    cst_key VARCHAR(50),
    cst_firstname VARCHAR(50),
    cst_lastname VARCHAR(50),
    cst_marital_status VARCHAR(50),
    cst_gndr VARCHAR(50),
    cst_create_date DATE,
	dwh_create_date TIMESTAMP DEFAULT NOW()
);

-- ==========================================
-- CRM PRODUCT INFORMATION
-- ==========================================
DROP TABLE IF EXISTS silver.crm_prd_info CASCADE;
CREATE TABLE silver.crm_prd_info(
    prd_id INT,
    prd_key VARCHAR(50),
	cat_id VARCHAR (50),
    prd_nm VARCHAR(50),
    prd_cost INT,
    prd_line VARCHAR(50),
    prd_start_dt DATE,
    prd_end_dt DATE,
	dwh_create_date TIMESTAMP DEFAULT NOW()
);


-- ==========================================
-- CRM SALES DETAILS
-- ==========================================
DROP TABLE IF EXISTS silver.crm_sales_details CASCADE;
CREATE TABLE silver.crm_sales_details(
    sls_ord_num VARCHAR(50),
    sls_prd_key VARCHAR(50),
    sls_cust_id INT,
    sls_order_dt DATE,
    sls_ship_dt DATE,
    sls_due_dt DATE,
	sls_price NUMERIC,
	sls_quantity INT,
    sls_sales NUMERIC,
	dwh_create_date TIMESTAMP DEFAULT NOW()
);

-- ==========================================
-- ERP CUSTOMER
-- ==========================================
DROP TABLE IF EXISTS silver.erp_cust_az12 CASCADE;
CREATE TABLE silver.erp_cust_az12(
    cid VARCHAR(50),
    bdate DATE,
    gen VARCHAR(50),
	dwh_create_date TIMESTAMP DEFAULT NOW()
);

-- ==========================================
-- ERP LOCATION
-- ==========================================
DROP TABLE IF EXISTS silver.erp_loc_a101 CASCADE;
CREATE TABLE silver.erp_loc_a101(
    cid VARCHAR(50),
    cntry VARCHAR(50),
	dwh_create_date TIMESTAMP DEFAULT NOW()
);

-- ==========================================
-- ERP PRODUCT CATEGORY
-- ==========================================
DROP TABLE IF EXISTS silver.erp_px_cat_g1v2 CASCADE;
CREATE TABLE silver.erp_px_cat_g1v2(
    cat_id VARCHAR(50),
    cat VARCHAR(50),
    subcat VARCHAR(50),
    maintenance VARCHAR(50),
	dwh_create_date TIMESTAMP DEFAULT NOW()
);



