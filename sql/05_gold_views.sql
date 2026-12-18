USE NexusMartDWH;
GO

CREATE OR ALTER VIEW gold.dim_customers AS
SELECT
    DENSE_RANK() OVER (ORDER BY ci.cst_id) AS customer_sk,
    ci.cst_id                              AS customer_id,
    ci.cst_key                             AS customer_code,
    ci.cst_firstname                       AS first_name,
    ci.cst_lastname                        AS last_name,
    COALESCE(NULLIF(la.cntry, N'n/a'), N'Unknown') AS country,
    ci.cst_marital_status                  AS marital_status,
    CASE WHEN ci.cst_gndr <> N'n/a' THEN ci.cst_gndr
         ELSE COALESCE(NULLIF(ca.gen, N''), N'n/a') END AS gender,
    ca.bdate                               AS birth_date,
    ci.cst_create_date                     AS created_date
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca ON ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101  la ON ci.cst_key = la.cid;
GO

CREATE OR ALTER VIEW gold.dim_products AS
SELECT
    DENSE_RANK() OVER (ORDER BY pn.prd_start_dt, pn.prd_key) AS product_sk,
    pn.prd_id       AS product_id,
    pn.prd_key      AS product_key,
    pn.prd_nm       AS product_name,
    pn.cat_id       AS category_id,
    pc.cat          AS category,
    pc.subcat       AS subcategory,
    pc.maintenance  AS maintenance,
    pn.prd_cost     AS unit_cost,
    pn.prd_line     AS product_line,
    pn.prd_start_dt AS start_date
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_px_cat_g1v2 pc ON pn.cat_id = pc.id
WHERE pn.prd_end_dt IS NULL;
GO

CREATE OR ALTER VIEW gold.fact_sales AS
SELECT
    sd.sls_ord_num  AS order_number,
    pr.product_sk   AS product_sk,
    cu.customer_sk  AS customer_sk,
    sd.sls_order_dt AS order_date,
    sd.sls_ship_dt  AS ship_date,
    sd.sls_due_dt   AS due_date,
    YEAR(sd.sls_order_dt) * 100 + MONTH(sd.sls_order_dt) AS order_yyyymm,
    sd.sls_sales    AS sales_amount,
    sd.sls_quantity AS quantity,
    sd.sls_price    AS unit_price,
    CAST(sd.sls_sales - (sd.sls_quantity * COALESCE(pr.unit_cost, 0)) AS BIGINT) AS gross_profit_est
FROM silver.crm_sales_details sd
LEFT JOIN gold.dim_products  pr ON sd.sls_prd_key = pr.product_key
LEFT JOIN gold.dim_customers cu ON sd.sls_cust_id = cu.customer_id;
GO
