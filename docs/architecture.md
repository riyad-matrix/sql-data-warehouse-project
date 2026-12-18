# Architecture Documentation

## 1. Medallion Layer Responsibilities

| Layer | Schema | Materialization | Purpose |
| :--- | :--- | :--- | :--- |
| **Bronze** | `bronze` | Tables (Truncate & Load) | Exact mirror of source ERP/CRM CSV files for auditability and replay. |
| **Silver** | `silver` | Tables (Truncate & Load) | Deduplicated, trimmed, standardized types, fixed invalid dates & calculated sales. |
| **Gold** | `gold` | Views (Star Schema) | Business-ready dimensions (`dim_customers`, `dim_products`) and fact (`fact_sales`). |
| **Ops** | `ops` | Tables & Views | Execution telemetry (`etl_run_log`) and automated quality checks (`vw_quality_summary`). |

## 2. Source-to-Target Integration Rules
- **CRM (`cust_info`)** is the primary source for customer master attributes and gender.
- **ERP (`cust_az12`)** enriches customer birthdate and acts as fallback for missing/unknown gender.
- **ERP (`loc_a101`)** enriches normalized country names.
- **ERP (`px_cat_g1v2`)** enriches product category, subcategory, and maintenance flags.
