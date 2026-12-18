USE NexusMartDWH;
GO

-- 1. Monthly Revenue & Gross Profit Trend
SELECT
    order_yyyymm,
    COUNT(DISTINCT order_number) AS total_orders,
    SUM(sales_amount)            AS total_revenue,
    SUM(gross_profit_est)        AS est_gross_profit
FROM gold.fact_sales
WHERE order_yyyymm IS NOT NULL
GROUP BY order_yyyymm
ORDER BY order_yyyymm;

-- 2. Top 10 Products by Estimated Profit
SELECT TOP 10
    p.product_name,
    p.category,
    SUM(f.quantity)         AS units_sold,
    SUM(f.sales_amount)     AS revenue,
    SUM(f.gross_profit_est) AS est_profit
FROM gold.fact_sales f
JOIN gold.dim_products p ON f.product_sk = p.product_sk
GROUP BY p.product_name, p.category
ORDER BY est_profit DESC;

-- 3. Revenue by Country
SELECT
    c.country,
    COUNT(DISTINCT c.customer_sk) AS customers,
    SUM(f.sales_amount)           AS total_revenue
FROM gold.fact_sales f
JOIN gold.dim_customers c ON f.customer_sk = c.customer_sk
GROUP BY c.country
ORDER BY total_revenue DESC;
