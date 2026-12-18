# Data Catalog (Gold Layer)

## `gold.dim_customers`
| Column | Type | Description |
| :--- | :--- | :--- |
| `customer_sk` | BIGINT | Surrogate key generated via `DENSE_RANK()` |
| `customer_id` | INT | Source CRM customer identifier |
| `customer_code` | NVARCHAR(50) | Natural business key (`cst_key`) |
| `first_name` | NVARCHAR(50) | Trimmed first name |
| `last_name` | NVARCHAR(50) | Trimmed last name |
| `country` | NVARCHAR(50) | Standardized country (`Unknown` if blank) |
| `marital_status` | NVARCHAR(20) | `Single`, `Married`, or `n/a` |
| `gender` | NVARCHAR(20) | CRM primary, ERP fallback |
| `birth_date` | DATE | Future dates nullified |
| `created_date` | DATE | Customer creation date |

## `gold.dim_products`
| Column | Type | Description |
| :--- | :--- | :--- |
| `product_sk` | BIGINT | Surrogate key |
| `product_id` | INT | Source product ID |
| `product_key` | NVARCHAR(50) | Clean product SKU |
| `product_name` | NVARCHAR(100) | Product display name |
| `category_id` | NVARCHAR(50) | Extracted category code |
| `category` | NVARCHAR(50) | ERP category name |
| `subcategory` | NVARCHAR(50) | ERP subcategory name |
| `maintenance` | NVARCHAR(20) | Maintenance required flag |
| `unit_cost` | INT | Standardized cost (`0` if NULL) |
| `product_line` | NVARCHAR(30) | `Mountain`, `Road`, `Touring`, `Other Sales`, `n/a` |
| `start_date` | DATE | Effective start date (active records only) |

## `gold.fact_sales`
| Column | Type | Description |
| :--- | :--- | :--- |
| `order_number` | NVARCHAR(50) | Order identifier |
| `product_sk` | BIGINT | FK to `gold.dim_products` |
| `customer_sk` | BIGINT | FK to `gold.dim_customers` |
| `order_date` | DATE | Order date |
| `ship_date` | DATE | Shipping date |
| `due_date` | DATE | Due date |
| `order_yyyymm` | INT | Integer partition/trend key (`YYYYMM`) |
| `sales_amount` | INT | Reconciled sales (`quantity * abs(price)` if inconsistent) |
| `quantity` | INT | Units sold |
| `unit_price` | INT | Derived if invalid/zero |
| `gross_profit_est` | BIGINT | `sales_amount - (quantity * unit_cost)` |
