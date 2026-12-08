/*
===========================================================
Purpose: Create Silver Layer Tables for Data Warehouse
===========================================================

Description:
This script prepares the Silver layer of the data warehouse by
dropping existing tables (if they already exist) and recreating
them with the required structure.

The Silver layer stores cleaned and standardized data received
from CRM and ERP source systems before it is transformed into
business-ready analytics models in the Gold layer.

Process Performed:
1. Check whether the target table exists.
2. Drop the existing table to ensure a fresh structure.
3. Create the table with the defined columns.
4. Add 'dwh_create_date' to track when records are loaded
   into the data warehouse.

Tables Created:

CRM Tables:
------------
1. Silver.crm_cust_info
   - Stores customer master information.
   - Includes customer ID, key, name, marital status,
     gender, and account creation date.

2. Silver.crm_prd_info
   - Stores product master information.
   - Includes product details, category key, product line,
     cost, and product validity dates.

3. Silver.crm_sales_details
   - Stores sales transaction data.
   - Includes order information, customer references,
     product references, quantities, prices, and sales amounts.

ERP Tables:
------------
4. Silver.erp_cust_az12
   - Stores additional customer attributes from ERP.
   - Includes customer ID, birth date, and gender.

5. Silver.erp_loc_a101
   - Stores customer location information.
   - Includes customer ID and country.

6. Silver.erp_px_cat_g1v2
   - Stores product category information.
   - Includes category, subcategory, and maintenance details.

Audit Column:
-------------
dwh_create_date DATETIME2 DEFAULT GETDATE()

This column automatically records the timestamp when a record
is inserted into the Silver layer table, supporting data
lineage and auditing.

Author: [Your Name]
Created: [Date]
===========================================================
*/

IF OBJECT_ID ('Silver.crm_cust_info', 'U') IS NOT NULL
	DROP TABLE Silver.crm_cust_info;
CREATE TABLE Silver.crm_cust_info (
	cst_id INT,
	cst_key NVARCHAR(50),
	cst_firstname NVARCHAR(50),
	cst_lastname NVARCHAR(50),
	cst_marital_status NVARCHAR(50),
	cst_gndr NVARCHAR(50),
	cst_create_date DATE,
    dwh_create_date DATETIME2 DEFAULT GETDATE()

);

IF OBJECT_ID ('Silver.crm_prd_info', 'U') IS NOT NULL
	DROP TABLE Silver.crm_prd_info;
CREATE TABLE Silver.crm_prd_info (
    prd_id        INT,
    cat_key       NVARCHAR(50),
    prd_key       NVARCHAR(50),
    prd_nm        NVARCHAR(100),
    prd_cost      INT,
    prd_line      NVARCHAR(50),
    prd_start_dt  DATE,
    prd_end_dt    DATE,
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('Silver.crm_sales_details', 'U') IS NOT NULL
	DROP TABLE Silver.crm_sales_details;
CREATE TABLE Silver.crm_sales_details (
    sls_ord_num    NVARCHAR(50),
    sls_prd_key    NVARCHAR(50),
    sls_cust_id    INT,
    sls_order_dt   DATE,
    sls_ship_dt    DATE,
    sls_due_dt     DATE,
    sls_sales      INT,
    sls_quantity   INT,
    sls_price      INT,
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('Silver.erp_cust_az12', 'U') IS NOT NULL
	DROP TABLE Silver.erp_cust_az12;
CREATE TABLE Silver.erp_cust_az12 (
    CID     NVARCHAR(50),
    BDATE   DATE,
    GEN     NVARCHAR(50),
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('Silver.erp_loc_a101', 'U') IS NOT NULL
	DROP TABLE Silver.erp_loc_a101;
CREATE TABLE Silver.erp_loc_a101 (
    CID     NVARCHAR(50),
    CNTRY   NVARCHAR(100),
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID ('Silver.erp_px_cat_g1v2', 'U') IS NOT NULL
	DROP TABLE Silver.erp_px_cat_g1v2;
CREATE TABLE Silver.erp_px_cat_g1v2 (
    ID           NVARCHAR(50),
    CAT          NVARCHAR(100),
    SUBCAT       NVARCHAR(100),
    MAINTENANCE  NVARCHAR(50),
    dwh_create_date DATETIME2 DEFAULT GETDATE()
);
