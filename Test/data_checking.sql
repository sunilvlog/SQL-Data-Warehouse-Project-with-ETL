/*
-- TO FIND DUPLICATES with PRIMARY KEY
SELECT 
*
FROM (
	SELECT 
	*,
	ROW_NUMBER() OVER (PARTITION BY cst_id ORDER BY cst_create_date DESC) AS flag_last
	FROM Bronze.crm_cust_info
)t WHERE flag_last != 1
*/

/*
-- TO CHECK EXTRA SPACE IN COLUMNS
SELECT 
*
FROM Bronze.crm_cust_info
WHERE cst_firstname != TRIM(cst_firstname)
*/

/*
-- CHECK THE CONSISTENCY OF VALUES IN LOW CARTINALITY COLUMNS
SELECT cst_marital_status
FROM Bronze.crm_cust_info
GROUP BY cst_marital_status
*/
