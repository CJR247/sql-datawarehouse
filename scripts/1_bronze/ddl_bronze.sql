-- ==========================================
-- BRONZE LAYER - RAW DATA
-- ==========================================
-- Initializes the data warehouse schemas and Bronze tables.
-- Bronze stores raw CRM and ERP data with minimal transformation.
-- Existing tables are dropped and recreated so the ETL pipeline
-- can be rerun from scratch.
--
-- Data Flow:
-- Source Files → Bronze → Silver → Gold → Power BI

-- ==========================================
-- DATABASE SCHEMA INITIALIZATION
-- ==========================================
-- Create the data warehouse layers if they do not already exist.
-- Bronze stores raw data, Silver stores cleaned/transformed data,
-- and Gold contains business-ready data for reporting and analytics.

CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;

-- ==========================================
-- RESET BRONZE TABLES
-- ==========================================
-- Remove existing Bronze tables so the layer can be rebuilt from
-- the latest source data. CASCADE is intentionally not used here
-- because Bronze tables should not have downstream dependencies
-- in this pipeline stage.

DROP TABLE IF EXISTS bronze.crm_cust_info;
DROP TABLE IF EXISTS bronze.crm_prd_info;
DROP TABLE IF EXISTS bronze.crm_sales_details;
DROP TABLE IF EXISTS bronze.erp_cust_az12;
DROP TABLE IF EXISTS bronze.erp_loc_a101;
DROP TABLE IF EXISTS bronze.erp_px_cat_g1v2;



-- ==========================================
-- CRM CUSTOMER INFORMATION
-- ==========================================

CREATE TABLE bronze.crm_cust_info(
    cst_id INT,
    cst_key VARCHAR(50),
    cst_firstname VARCHAR(50),
    cst_lastname VARCHAR(50),
    cst_marital_status VARCHAR(50),
    cst_gndr VARCHAR(50),
    cst_create_date DATE
);

-- ==========================================
-- CRM PRODUCT INFORMATION
-- ==========================================

CREATE TABLE bronze.crm_prd_info(
    prd_id INT,
    prd_key VARCHAR(50),
    prd_nm VARCHAR(50),
    prd_cost INT,
    prd_line VARCHAR(50),
    prd_start_dt DATE,
    prd_end_dt DATE
);


-- ==========================================
-- CRM SALES DETAILS
-- ==========================================

CREATE TABLE bronze.crm_sales_details(
    sls_ord_num VARCHAR(50),
    sls_prd_key VARCHAR(50),
    sls_cust_id INT,
    sls_order_dt INT,
    sls_ship_dt INT,
    sls_due_dt INT,
    sls_sales INT,
    sls_quantity INT,
    sls_price INT
);

-- ==========================================
-- ERP CUSTOMER
-- ==========================================

CREATE TABLE bronze.erp_cust_az12(
    cid VARCHAR(50),
    bdate DATE,
    gen VARCHAR(50)
);

-- ==========================================
-- ERP LOCATION
-- ==========================================

CREATE TABLE bronze.erp_loc_a101(
    cid VARCHAR(50),
    cntry VARCHAR(50)
);

-- ==========================================
-- ERP PRODUCT CATEGORY
-- ==========================================

CREATE TABLE bronze.erp_px_cat_g1v2(
    cat_id VARCHAR(50),
    cat VARCHAR(50),
    subcat VARCHAR(50),
    maintenance VARCHAR(50)
);



