USE NexusMartDWH;
GO

CREATE OR ALTER VIEW ops.vw_quality_summary AS
WITH checks AS (
    SELECT N'silver.crm_cust_info_dup_or_null_pk' AS check_name, COUNT(*) AS violations
    FROM (SELECT cst_id FROM silver.crm_cust_info GROUP BY cst_id HAVING COUNT(*) > 1 OR cst_id IS NULL) t
    UNION ALL
    SELECT N'silver.crm_prd_info_dup_or_null_pk', COUNT(*)
    FROM (SELECT prd_id FROM silver.crm_prd_info GROUP BY prd_id HAVING COUNT(*) > 1 OR prd_id IS NULL) t
    UNION ALL
    SELECT N'silver.crm_sales_invalid_dates', COUNT(*)
    FROM silver.crm_sales_details
    WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt
    UNION ALL
    SELECT N'silver.crm_sales_math_mismatch', COUNT(*)
    FROM silver.crm_sales_details
    WHERE sls_sales != sls_quantity * sls_price OR sls_sales <= 0 OR sls_quantity <= 0 OR sls_price <= 0
    UNION ALL
    SELECT N'gold.dim_customers_dup_sk', COUNT(*)
    FROM (SELECT customer_sk FROM gold.dim_customers GROUP BY customer_sk HAVING COUNT(*) > 1) t
    UNION ALL
    SELECT N'gold.dim_products_dup_sk', COUNT(*)
    FROM (SELECT product_sk FROM gold.dim_products GROUP BY product_sk HAVING COUNT(*) > 1) t
    UNION ALL
    SELECT N'gold.fact_sales_orphan_fk', COUNT(*)
    FROM gold.fact_sales f
    LEFT JOIN gold.dim_customers c ON f.customer_sk = c.customer_sk
    LEFT JOIN gold.dim_products  p ON f.product_sk  = p.product_sk
    WHERE c.customer_sk IS NULL OR p.product_sk IS NULL
)
SELECT
    check_name,
    violations,
    CASE WHEN violations = 0 THEN N'PASS' ELSE N'FAIL' END AS gate_status
FROM checks;
GO
