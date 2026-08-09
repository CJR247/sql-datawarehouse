-- ==========================================
-- BRONZE LAYER - DATA LOADING
-- ==========================================
-- Clears existing Bronze data and reloads the latest
-- raw CRM and ERP data from the source CSV files.
--
-- Process:
-- Source CSV Files → Bronze Tables
-- ==========================================

-- ==========================================
-- CRM CUSTOMER INFORMATION
-- ==========================================

TRUNCATE TABLE bronze.crm_cust_info;

copy bronze.crm_cust_info
FROM 'D:/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_crm/cust_info.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');

-- ==========================================
-- CRM PRODUCT INFORMATION
-- ==========================================
TRUNCATE TABLE bronze.crm_prd_info;

copy bronze.crm_prd_info
FROM 'D:/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_crm/prd_info.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');

-- ==========================================
-- CRM SALES DETAILS
-- ==========================================
TRUNCATE TABLE bronze.crm_sales_details;

copy bronze.crm_sales_details
FROM 'D:/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_crm/sales_details.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');

-- ==========================================
-- ERP CUSTOMER
-- ==========================================
TRUNCATE TABLE bronze.erp_cust_az12;

copy bronze.erp_cust_az12
FROM 'D:/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_erp/CUST_AZ12.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');

-- ==========================================
-- ERP LOCATION
-- ==========================================
TRUNCATE TABLE bronze.erp_loc_a101;

copy bronze.erp_loc_a101
FROM 'D:/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_erp/LOC_A101.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');

-- ==========================================
-- ERP PRODUCT CATEGORY
-- ==========================================
TRUNCATE TABLE bronze.erp_px_cat_g1v2;

copy bronze.erp_px_cat_g1v2
FROM 'D:/SQL/sql-data-warehouse-project/sql-data-warehouse-project/datasets/source_erp/PX_CAT_G1V2.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',');


