/*
Gold.Dim_Customers:
Creates a customer dimension table by integrating customer data from CRM and ERP systems. The view generates a surrogate customer key, 
standardises customer attributes, resolves missing gender values using ERP data, and enriches records with country, birthday, and 
customer creation details for analytical reporting.

Gold.Dim_Products:
Creates a product dimension table by combining product and category information. The view generates a surrogate product key, 
enriches products with category and subcategory details, includes cost and maintenance attributes, 
and retains only active products for reporting and analysis.

Gold.Fact_Sales:
Creates a sales fact table by linking sales transactions to customer and product dimensions. The view stores key business metrics, 
including sales amount, quantity, price, order date, shipping date, and due date, enabling sales performance analysis across customers 
and products.
*/

-- Drop and recreate Customer Dimension
DROP VIEW IF EXISTS Gold.Dim_Customer;
GO

CREATE VIEW Gold.Dim_Customers AS
SELECT
    ROW_NUMBER() OVER(ORDER BY ci.cst_id) AS Customer_key,
    ci.cst_id AS Customer_Id,
    ci.cst_key AS Customer_Number,
    ci.cst_firstname AS First_name,
    ci.cst_lastname AS Last_name,
    ci.cst_marital_status AS Marital_Status,
    CASE
        WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr
        ELSE COALESCE(ca.GEN, 'n/a')
    END AS Gender,
    caz.CNTRY AS Country,
    ca.BDATE AS Birthday,
    ci.cst_create_date AS Created
FROM Silver.crm_cust_info AS ci
LEFT JOIN Silver.erp_cust_az12 AS ca
    ON ci.cst_key = ca.CID
LEFT JOIN Silver.erp_loc_a101 AS caz
    ON ci.cst_key = caz.CID;
GO

-- Drop and recreate Product Dimension
DROP VIEW IF EXISTS Gold.Dim_Products;
GO

CREATE VIEW Gold.Dim_Products AS
SELECT
    ROW_NUMBER() OVER(ORDER BY pia.prd_start_dt, pia.prd_key) AS Product_key,
    pia.prd_id AS Product_id,
    pia.prd_key AS Product_number,
    pia.prd_nm AS Product_name,
    pia.cat_key AS Category_id,
    pc.CAT AS Category,
    pc.SUBCAT AS Subcategory,
    pia.prd_cost AS Cost,
    pia.prd_line AS Product_line,
    pc.MAINTENANCE AS Maintenance,
    pia.prd_start_dt AS Start_date
FROM Silver.crm_prd_info AS pia
LEFT JOIN Silver.erp_px_cat_g1v2 AS pc
    ON pia.cat_key = pc.ID
WHERE pia.prd_end_dt IS NULL;
GO

-- Drop and recreate Sales Fact
DROP VIEW IF EXISTS Gold.Fact_Sales;
GO

CREATE VIEW Gold.Fact_Sales AS
SELECT
    sd.sls_ord_num AS Order_number,
    dp.Product_key,
    dc.Customer_key,
    sd.sls_order_dt AS Order_date,
    sd.sls_ship_dt AS Shipping_date,
    sd.sls_due_dt AS Due_date,
    sd.sls_sales AS Sales,
    sd.sls_quantity AS Quantity,
    sd.sls_price AS Price
FROM Silver.crm_sales_details AS sd
LEFT JOIN Gold.Dim_Customers AS dc
    ON sd.sls_cust_id = dc.Customer_Id
LEFT JOIN Gold.Dim_Products AS dp
    ON sd.sls_prd_key = dp.Product_number;
GO
