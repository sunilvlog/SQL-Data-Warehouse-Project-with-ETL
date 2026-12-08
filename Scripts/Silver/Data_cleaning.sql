/*
===========================================================
Procedure: Silver.Load_Silver

Purpose:
Loads data from the Bronze layer into the Silver layer by
applying data cleansing, standardization, validation, and
deduplication rules.

Key Transformations:
- Removes duplicate customer records.
- Standardizes gender and marital status values.
- Cleans and enriches product information.
- Validates sales dates, prices, and sales amounts.
- Standardizes customer demographic and location data.
- Loads product category reference data.

Load Strategy:
Full Refresh (TRUNCATE + INSERT)

Source Layer : Bronze
Target Layer : Silver
===========================================================
*/

CREATE OR ALTER PROCEDURE Silver.Load_Silver AS
BEGIN

	PRINT ('TRUNCATE TABLE: Silver.crm_cust_info ')
	TRUNCATE TABLE Silver.crm_cust_info;
	PRINT ('INSERT DATA: Silver.crm_cust_info ')
	INSERT INTO Silver.crm_cust_info (
		cst_id,
		cst_key,
		cst_firstname,
		cst_lastname,
		cst_marital_status,
		cst_gndr,
		cst_create_date
	)

	SELECT
	cst_id,
	cst_key,
	TRIM(cst_firstname) AS cst_firstname,
	TRIM(cst_lastname) AS cst_lastname,
	CASE WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'SINGLE'
		WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'MARRIED'
		ELSE 'n/a' 
	END cst_marital_status, -- normalize marital status to readable format 
	CASE WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'MALE'
		WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'FEMALE'
		ELSE 'n/a'
	END cst_gndr,-- normalize gender status to readable format 
	cst_create_date
	FROM (
		SELECT 
		*,
		ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last
		FROM Bronze.crm_cust_info
	)t WHERE flag_last = 1;

	PRINT ('---------------------------------------------------------------------------------- ')
	PRINT ('TRUNCATE TABLE: silver.crm_prd_info ')
	TRUNCATE TABLE silver.crm_prd_info;
	PRINT ('INSERT DATA: silver.crm_prd_info ')
	INSERT INTO silver.crm_prd_info (
		prd_id,
		cat_key,
		prd_key,
		prd_nm,
		prd_cost,
		prd_line,
		prd_start_dt,
		prd_end_dt
	)

	SELECT
	prd_id,
	SUBSTRING(prd_key, 1, 5) AS cat_key,
	SUBSTRING(prd_key, 7, LEN(prd_key)) AS prd_key,
	prd_nm,
	ISNULL(prd_cost, 0) AS prd_cost,
	CASE UPPER(TRIM(prd_line))
		WHEN 'S' THEN 'Other sales'
		WHEN 'R' THEN 'Road'
		WHEN 'M' THEN 'Mountain'
		WHEN 'O' THEN 'Turing'
		ELSE 'n/a'
	END prd_line,
	prd_start_dt,
	DATEADD(Day, -1, LEAD(prd_start_dt) OVER (PARTITION BY prd_key ORDER BY prd_start_dt)) AS prd_end_dt 
	FROM Bronze.crm_prd_info;

	PRINT ('---------------------------------------------------------------------------------- ')
	PRINT ('TRUNCATE TABLE: silver.crm_sales_details ')
	TRUNCATE TABLE silver.crm_sales_details
	PRINT ('INSERT DATA: silver.crm_sales_details ')
	INSERT INTO silver.crm_sales_details (
		sls_ord_num,
		sls_prd_key,
		sls_cust_id,
		sls_order_dt,
		sls_ship_dt,
		sls_due_dt,
		sls_sales,
		sls_quantity,
		sls_price
	)

	SELECT sls_ord_num,
	sls_prd_key,
	sls_cust_id,
	CASE WHEN sls_order_dt = 0 OR LEN(sls_order_dt) != 8 THEN NULL
		ELSE CAST(CAST(sls_order_dt AS nvarchar) AS DATE) 
	END sls_order_dt,
	CASE WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) != 8 THEN NULL
		ELSE CAST(CAST(sls_ship_dt AS nvarchar) AS DATE) 
	END sls_ship_dt,
	CASE WHEN sls_due_dt = 0 OR LEN(sls_due_dt) != 8 THEN NULL
		ELSE CAST(CAST(sls_due_dt AS nvarchar) AS DATE) 
	END sls_due_dt,
	CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales !=  sls_quantity * ABS(sls_price)
		THEN sls_quantity * ABS(sls_price)
		ELSE sls_sales
	END AS sls_sales,
	sls_quantity,
	CASE WHEN sls_price IS NULL OR sls_sales <= 0
		THEN sls_sales / NULLIF(sls_quantity,0)
		ELSE sls_price
	END AS sls_price   
	FROM Bronze.crm_sales_details;

	PRINT ('---------------------------------------------------------------------------------- ')
	PRINT ('TRUNCATE TABLE: silver.crm_sales_details ')
	TRUNCATE TABLE silver.crm_sales_details
	PRINT ('INSERT DATA: silver.crm_sales_details ')
	INSERT INTO Silver.erp_cust_az12 (
		CID,
		BDATE,
		GEN
	)

	SELECT 
	CASE WHEN CID LIKE 'NAS%' THEN SUBSTRING(CID, 4, LEN(CID))
		ELSE CID
	END AS CID,
	CASE WHEN BDATE > GETDATE() THEN NULL
		ELSE BDATE
	END AS BDATE,
	CASE WHEN UPPER(TRIM(GEN)) IN ('F', 'FEMALE') THEN 'Female'
		WHEN UPPER(TRIM(GEN)) IN ('M', 'MALE') THEN 'Male'
		ELSE 'n/a'
	END AS GEN
	FROM Bronze.erp_cust_az12;

	PRINT ('---------------------------------------------------------------------------------- ')
	PRINT ('TRUNCATE TABLE: Silver.erp_loc_a101 ')
	TRUNCATE TABLE Silver.erp_loc_a101
	PRINT ('INSERT DATA: Silver.erp_loc_a101 ')
	INSERT INTO Silver.erp_loc_a101(
		CID,
		CNTRY
	)

	SELECT
	REPLACE(CID, '-', '') AS CID,
	CASE WHEN TRIM(CNTRY) = 'DE' THEN 'Germany'
		WHEN TRIM(CNTRY) IN ('US', 'USA') THEN 'United State'
		ELSE TRIM(CNTRY)
	END AS CNTRY
	FROM Bronze.erp_loc_a101;

	PRINT ('---------------------------------------------------------------------------------- ')
	PRINT ('TRUNCATE TABLE: erp_px_cat_g1v2 ')
	TRUNCATE TABLE Silver.erp_px_cat_g1v2
	PRINT ('INSERT DATA: erp_px_cat_g1v2 ')
	INSERT INTO Silver.erp_px_cat_g1v2(
		ID,
		CAT,
		SUBCAT,
		MAINTENANCE
	)

	SELECT
	ID,
	CAT,
	SUBCAT,
	MAINTENANCE
	FROM Bronze.erp_px_cat_g1v2
END
