# NexusMart Medallion Data Warehouse (SQL Server)

A production-style, **Medallion Architecture (Bronze → Silver → Gold)** SQL Server Data Warehouse consolidating ERP and CRM datasets into a Star Schema optimized for analytics, reporting, and automated data-quality gates.

> **Attribution:** Architecture pattern and sample dataset structure adapted from **Baraa Khatib Salkini** (*Data With Baraa*, MIT License), extended with persistent ETL audit logging (`ops.etl_run_log`), parameterized ingestion (`@data_root`), surrogate-key lineage, and automated PASS/FAIL quality gates.

## Architecture Overview

```text
[CSV Sources: CRM + ERP]
          │
          ▼  (Parameterized BULK INSERT + Audit Logging)
   [Bronze Layer]  ── Raw ingestion tables (as-is)
          │
          ▼  (Cleansing, Deduplication, Normalization)
   [Silver Layer]  ── Conformed, typed, clean tables
          │
          ▼  (Star Schema Views + Derived Metrics)
    [Gold Layer]   ── dim_customers, dim_products, fact_sales
          │
          ▼
    [Ops Layer]    ── ops.etl_run_log, ops.vw_quality_summary
```

## Key Engineering Upgrades
- **Persistent ETL Observability:** Logs `run_id`, `layer_name`, `rows_loaded`, `duration_sec`, `status`, and `error_message` into `ops.etl_run_log`.
- **Parameterized Ingestion:** `bronze.sp_load_all` accepts `@data_root` so pipelines run seamlessly on Linux (`/var/opt/mssql/...`) or Windows without hard-coded paths.
- **Automated Quality Gates:** `ops.vw_quality_summary` surfaces a single `PASS`/`FAIL` report covering PK uniqueness, date sanity, and Star Schema referential integrity.
- **Business-Ready Gold Metrics:** Includes `order_yyyymm` and `gross_profit_est` directly in `gold.fact_sales`.

## Repository Structure
```text

sql-data-warehouse-project/
├── docs/
│   ├── architecture.md
│   └── data_catalog.md
├── sql/
│   ├── 00_init_warehouse.sql
│   ├── 01_bronze_ddl.sql
│   ├── 02_sp_load_bronze.sql
│   ├── 03_silver_ddl.sql
│   ├── 04_sp_load_silver.sql
│   ├── 05_gold_views.sql
│   ├── 06_quality_gates.sql
│   └── 07_analytics_kpis.sql
├── tests/
│   └── run_checks.sql
├── LICENSE
└── README.md
```
## Quick Start (SQL Server / `sqlcmd`)
.
1. Copy the ERP and CRM CSV files into `datasets/crm/` and `datasets/erp/` (or mount them to `/var/opt/mssql/imports/nexusmart`).
2. Run scripts in order:

3. Raw ERP/CRM CSV files are kept out of version control for repo hygiene; mount them locally and pass the path via EXEC bronze.sp_load_all @data_root = N'...'; (adapted from Data With Baraa's MIT-licensed sample structure).   

```bash
sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -i sql/00_init_warehouse.sql
sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -i sql/01_bronze_ddl.sql
sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -i sql/02_sp_load_bronze.sql
sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -i sql/03_silver_ddl.sql
sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -i sql/04_sp_load_silver.sql
sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -i sql/05_gold_views.sql
sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -i sql/06_quality_gates.sql
```

3. Execute the ETL pipeline:

```sql
USE NexusMartDWH;
GO
EXEC bronze.sp_load_all @data_root = N'/var/opt/mssql/imports/nexusmart';
EXEC silver.sp_load_all;
```

4. Run quality gates & KPI queries:

```bash
sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -d NexusMartDWH -i tests/run_checks.sql
sqlcmd -S localhost -U sa -P "$SA_PASSWORD" -d NexusMartDWH -i sql/07_analytics_kpis.sql
```

## License
Licensed under the [MIT License](LICENSE).
