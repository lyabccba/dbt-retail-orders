# dbt Retail Orders - Practice Project

A hands-on dbt project that turns raw e-commerce order data into clean, tested staging and mart models. 
Built to learn dbt the way it is actually used in data-analyst roles: layered modelling, sources, tests and docs

- Practice data only: 5 seed files are synthetic CSVs.
- (100 rows each). generated for learning, no real customer data.


## 

- **Staging** ('models/staging/'): cleans and renames raw seeds, one model per source table, with a 'full_name' field built on 'stg_customers'.
- **Marts** ('models/mart/'): `fct_orders` (one row per order, with the total amount) and `dim_customers` (one row per customer, with completed order count and lifetime spend).
- **Tests**: 7/7 passing — `unique` + `not_null` on `order_id`, `order_item_id` and `customer_id`, plus `accepted_values` on order `status`.
- **Docs / lineage**: `dbt docs` lineage verified end to end — seeds → staging → `fct_orders` → `dim_customers`.


## Data

| Seed | Rows | Notes |
| --- | --- | --- |
| `customers` | 100 | `customer_id`, name, email, city/province/country, `signup_date` |
| `products` | 100 | product catalogue |
| `orders` | 100 | one row per order, with `status` |
| `order_items` | 100 | line items; only 65 of the 100 orders have any |
| `payments` | 100 | payment records |

Edge case worth noting: 35 of the 100 orders have no line items (24 of them are `completed`), so their amounts are coalesced to 0 in `fct_orders` instead of coming back as NULL.

## Stack

- dbt Core 1.12.7 with DuckDB
- DuckDB CLI 2.0.1 for ad-hoc exploration (SSMS-style table output)
- VS Code + PowerShell on Windows; everything runs locally

