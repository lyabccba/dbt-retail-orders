# dbt Retail Orders - Practice Project

A hands-on dbt project that turns raw e-commerce order data into clean, tested staging and mart models.
Built to learn dbt the way it is actually used in data-analyst roles: layered modelling, sources, tests and docs.

- Practice data only: the five seed files are synthetic CSVs (100 rows each), generated for learning. No real customer data.

## What it does

- **Staging** (`models/staging/`): five models, one per source table — `stg_orders`, `stg_order_items`, `stg_customers` (with a `full_name` field), `stg_products` and `stg_payments`.
  Each has a description and tests in `schema.yml`.

- **Marts** (`models/mart/`): `fct_orders` (one row per order, with the total amount; an incremental model keyed on `order_id`, with a 3-day lookback on `order_date`),
  `dim_customers` (one row per customer, with completed order count and lifetime spend) and `monthly_sales` (one row per month: total orders, completed orders, revenue from completed orders only, and average order value — newest month first).

- **Snapshots** (`snapshots/customers_snapshot.yml`): tracks every change to the customers source as a new version row (SCD Type 2), using the check strategy — the practice data has no `updated_at` column. Customer 1's move from Victoria to Vancouver is kept as a live two-version example.

- **Macros** (`macros/sum_completed.sql`): `sum_completed(column)` packs the repeated `sum(case when status = 'completed' ...)` logic into one reusable template — pass `1` to count completed orders,
  pass `'order_amount'` to sum their revenue. `monthly_sales` is refactored to use it; the numbers are identical before and after (Dec 2025: 5 orders, 3 completed, 213.73 revenue, 71.24 average).

- **Tests**: 12 passing — `unique` + `not_null` on `order_id`, `order_item_id`, `customer_id`, `product_id` and `payment_id`, plus `accepted_values` on order `status` (completed / shipped / returned /
  cancelled) and `payment_status` (success / refunded).

- **Docs / lineage**: `dbt docs` lineage verified end to end — seeds → staging → `fct_orders` → `dim_customers` / `monthly_sales`.

## Data

| Seed | Rows | Notes |
| --- | --- | --- |
| `customers` | 100 | `customer_id`, name, email, city/province/country, `signup_date` |
| `products` | 100 | product catalogue |
| `orders` | 100 | one row per order, with `status` |
| `order_items` | 100 | line items; only 65 of the 100 orders have any |
| `payments` | 100 | payment records; `payment_status` is only success / refunded |

Edge case worth noting: 35 of the 100 orders have no line items (24 of them are `completed`), so their amounts are coalesced to 0 in `fct_orders` instead of coming back as NULL. April 2024 has 0 completed orders, so its average order value in `monthly_sales` is NULL by design — no completed orders means no average to report.

## Stack

- dbt Core 1.12.7 with DuckDB
- DuckDB CLI 2.0.1 for ad-hoc exploration (SSMS-style table output)
- VS Code + PowerShell on Windows; everything runs locally

## Project structure

my_dbt_project/
├── models/
│   ├── sources.yml
│   ├── staging/
│   │   ├── schema.yml
│   │   ├── stg_orders.sql
│   │   ├── stg_order_items.sql
│   │   ├── stg_customers.sql
│   │   ├── stg_products.sql
│   │   └── stg_payments.sql
│   └── mart/
│       ├── schema.yml
│       ├── fct_orders.sql
│       ├── dim_customers.sql
│       └── monthly_sales.sql
├── macros/
│   └── sum_completed.sql
├── snapshots/
│   └── customers_snapshot.yml
├── seeds/
│   ├── customers.csv
│   ├── products.csv
│   ├── orders.csv
│   ├── order_items.csv
│   └── payments.csv
└── dbt_project.yml

## How to run

dbt build         # build everything + run all 12 tests
dbt build --select monthly_sales   # iterate on one model only
dbt snapshot      # capture dimension history
dbt docs generate
dbt docs serve  # lineage graph at localhost:8080

Explore the data directly:

.\duckdb my_dbt_project.duckdb
select * from monthly_sales;

## What I learned

- Layered modelling: raw seeds → staging → marts, with `source()` and `ref()` keeping the dependency graph explicit.
- Data testing in dbt, including the `accepted_values` argument-nesting gotcha (arguments must sit one level deeper than the test name).
- Coalescing empty amounts to 0 so downstream spend metrics stay numeric.
- Reading lineage in `dbt docs` to verify the model graph before shipping.
- Checking row-level logic before adding `group by` — verify the per-row `case` results first, then aggregate.
- Macros compile to plain SQL before DuckDB ever sees them (`target/compiled/` holds the expanded SQL; never edit it by hand).
- A mart has to earn its place: a pass-through copy of staging adds no value, so no `dim_products` — a mart is the dataset behind a report.
- Iterate with `--select <model>`, run a full `dbt build` before pushing.
- Incremental models: merge on `unique_key` instead of rebuilding; the watermark filter falls back to `order_date` + lookback because the practice data has no `updated_at` column. A source row deleted from history survives incremental runs but not `--full-refresh` — that experiment proves only the delta is processed.
- Snapshots: history is just the source table plus version columns (`dbt_valid_from` / `dbt_valid_to`); the row with `dbt_valid_to` NULL is the current version, and joining facts on the version window gives point-in-time-correct reports.

## Next

- Resume: add the dbt line now that the project is complete.