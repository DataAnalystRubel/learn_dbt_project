# learn_dbt_project — Databricks + dbt end-to-end (dirty data → clean marts)

Portfolio project: real-company-style **dirty** data (ecommerce, HR, sales) → Databricks (Unity Catalog) → dbt → star-schema marts.
Validated: 6 seeds, 27 models, 61 tests ran clean on Spark (57 pass, 4 intentional `warn` for orphan keys).

## 1. Architecture

```
raw_data/*.csv ──upload──> Volume ──01_load_raw_tables.sql──> dbt_catalog.raw_schema.* (all STRING)
                                                                   │  dbt source()
                                                      staging (views)   clean, type, standardise, de-duplicate
                                                      intermediate      business logic, recomputed amounts, DQ flags
                                                      marts (Delta)     dimensions / facts / aggregates
                                                      snapshots         SCD2 history of employees
```

| Layer | Schema | Materialisation | Rule |
|---|---|---|---|
| raw | `raw_schema` | Delta, all STRING | never modify |
| staging | `staging` | view | 1 model per source table, no joins except mapping seeds |
| intermediate | `intermediate` | view | joins + recomputed metrics + DQ flags |
| marts | `marts` | Delta table | facts get `OPTIMIZE` post-hook |

> **Catalog name:** Unity Catalog does not allow spaces, so `dbt catalog` → **`dbt_catalog`**.
> If `CREATE CATALOG` is blocked on your workspace, use `workspace` and change `vars.raw_catalog` + `profiles.yml`.

## 2. Setup (step by step)

1. **Databricks:** run `databricks_setup/00_create_catalog_schema.sql` (catalog, schema, volume `landing`).
2. **Upload CSVs:** Catalog → `dbt_catalog` → `raw_schema` → `landing` volume → *Upload to this volume* → all 11 files from `raw_data/`.
3. **Create raw tables:** run `databricks_setup/01_load_raw_tables.sql` (row counts printed at the end).
4. **Connect dbt:**
   ```bash
   pip install dbt-databricks          # dbt-core >= 1.8
   cp profiles.yml.example ~/.dbt/profiles.yml
   export DATABRICKS_HOST=...          # no https://
   export DATABRICKS_HTTP_PATH=...     # SQL Warehouse > Connection details
   export DATABRICKS_TOKEN=...         # User settings > Developer > Access tokens
   dbt debug
   ```
5. **Build:**
   ```bash
   dbt deps
   dbt seed                  # 6 mapping tables
   dbt run                   # 27 models
   dbt test                  # 61 tests (4 warn = known orphan keys)
   dbt snapshot              # SCD2 for employees
   dbt docs generate && dbt docs serve
   ```
   Or all in dependency order: `dbt build`.

## 3. Raw tables (11)

| Domain | Tables |
|---|---|
| ecommerce | `ecommerce_customers` (5.1k), `ecommerce_products` (308), `ecommerce_orders` (20k), `ecommerce_order_items` (60.8k), `ecommerce_payments` (20.5k) |
| hr | `hr_departments` (13), `hr_employees` (815), `hr_attendance` (25.3k) |
| sales | `sales_reps` (61), `sales_transactions` (30.2k), `sales_targets` (742) |

Cross-domain link: `sales_transactions.customer_id / product_id` → ecommerce dims.

## 4. Dirty-data catalogue (what is broken on purpose, where it is fixed)

| Problem in raw | Example | Fixed in |
|---|---|---|
| 4 mixed date formats | `2023-01-05`, `05/01/2023`, `01-05-2023`, `Jan 5, 2023` | macro `parse_date` |
| Money as text | `$1,234.50`, `1234.50 USD`, `USD 1,235.00` | macro `to_decimal` |
| Placeholder nulls | `''`, `NULL`, `N/A`, `unknown` | macro `clean_text` |
| Case / whitespace noise | `'  john   SMITH '` | `initcap`, `trim`, regex |
| Inconsistent categories | `USA/us/U.S.`, `canceled/CANCELLED`, `CC/Credit_Card` | 6 mapping **seeds** |
| Invalid emails / phones | `john@`, `a b@gmail.com`, `000` | `valid_email`, phone digit rule |
| Duplicate records | repeated customer / product / employee / payment / attendance rows | `qualify row_number()` |
| Orphan foreign keys | order → missing customer, item → missing product, employee → dept `D99` | flags + `relationships` tests (warn) |
| Impossible values | qty `0`/`-3`/`two`, price ≤ 0, salary ≤ 0, birth 1900/2031, 2030 order dates | rules in staging, flags in marts |
| Unreliable totals | raw `line_total` / `total_amount` ≠ qty × price | amounts **recomputed**; `is_total_mismatch` flag |
| Time-logic errors | check-out before check-in, termination before hire, self-managed employee | staging validation |
| Mixed time formats | `08:55` vs `9:05 AM` | macro `parse_time` |
| Quarter labels | `Q1`, `q1`, `1`, `Quarter 1` | regex in `stg_sales__targets` |

Prove it with `analyses/raw_data_quality_profile.sql` (`dbt compile`, then run the output in the SQL editor).

## 5. Models

- **Dimensions:** `dim_customers` (lifetime value + segment), `dim_products` (margin), `dim_employees`, `dim_sales_reps`, `dim_date`
- **Facts:** `fct_orders`, `fct_order_items`, `fct_sales_transactions`, `fct_attendance` (orphans kept with key `-1`)
- **Aggregates:** `agg_daily_revenue`, `agg_monthly_category_revenue`, `agg_rep_quarterly_performance` (actual vs target), `agg_department_headcount`
- **Macros:** `clean_text, parse_date, parse_time, to_decimal, to_int, to_bool, normalize_gender, valid_email, generate_schema_name`
- **Tests:** generic (unique, not_null, accepted_values, relationships, dbt_utils) + 4 singular tests incl. revenue reconciliation

## 6. Practice ideas (to make it job-ready)

1. Add `dbt source freshness` using `_loaded_at`.
2. Simulate an employee promotion (`UPDATE` raw salary/title) → `dbt snapshot` → inspect SCD2 rows.
3. Convert `fct_order_items` to `incremental` (`merge` on `order_item_key`).
4. Add `liquid_clustering` / `Z-ORDER` on `fct_orders(order_date)` and compare query time.
5. Add a GitHub Actions job: `dbt build --select state:modified+`.
6. Build a Power BI star-schema report on the `marts` schema (RLS by region).

## 7. Regenerate data

`raw_data/` and `seeds/` mapping files come from `generate_data.py` (run: `python generate_data.py .`), a seeded generator (`random.seed(42)`), so results are reproducible.
