# learn\_dbt\_project — Databricks + dbt end-to-end (dirty data → clean marts)

Portfolio project: real-company-style **dirty** data (ecommerce, HR, sales) → Databricks (Unity Catalog) → dbt → star-schema marts.
Validated: 6 seeds, 27 models, 61 tests ran clean on Spark (57 pass, 4 intentional `warn` for orphan keys).

## 1\. Architecture

```
raw\\\_data/\\\*.csv ──upload──> Volume ──01\\\_load\\\_raw\\\_tables.sql──> dbt\\\_catalog.raw\\\_schema.\\\* (all STRING)
                                                                   │  dbt source()
                                                      staging (views)   clean, type, standardise, de-duplicate
                                                      intermediate      business logic, recomputed amounts, DQ flags
                                                      marts (Delta)     dimensions / facts / aggregates
                                                      snapshots         SCD2 history of employees
```

|Layer|Schema|Materialisation|Rule|
|-|-|-|-|
|raw|`raw\\\_schema`|Delta, all STRING|never modify|
|staging|`staging`|view|1 model per source table, no joins except mapping seeds|
|intermediate|`intermediate`|view|joins + recomputed metrics + DQ flags|
|marts|`marts`|Delta table|facts get `OPTIMIZE` post-hook|

> \\\*\\\*Catalog name:\\\*\\\* Unity Catalog does not allow spaces, so `dbt catalog` → \\\*\\\*`dbt\\\_catalog`\\\*\\\*.
> If `CREATE CATALOG` is blocked on your workspace, use `workspace` and change `vars.raw\\\_catalog` + `profiles.yml`.

## 2\. Setup (step by step)

1. **Databricks:** run `databricks\\\_setup/00\\\_create\\\_catalog\\\_schema.sql` (catalog, schema, volume `raw_data`).
2. **Upload CSVs:** Catalog → `dbt\\\_catalog` → `raw\\\_schema` → `raw_data` volume → *Upload to this volume* → all 11 files from `raw\\\_data/`.
3. **Create raw tables:** run `databricks\\\_setup/01\\\_load\\\_raw\\\_tables.sql` (row counts printed at the end).
4. **Connect dbt:**

```bash
   pip install dbt-databricks          # dbt-core >= 1.8
   cp profiles.yml.example \\\~/.dbt/profiles.yml
   export DATABRICKS\\\_HOST=...          # no https://
   export DATABRICKS\\\_HTTP\\\_PATH=...     # SQL Warehouse > Connection details
   export DATABRICKS\\\_TOKEN=...         # User settings > Developer > Access tokens
   dbt debug
   ```

5. **Build:**

```bash
   dbt deps
   dbt seed                  # 6 mapping tables
   dbt run                   # 27 models
   dbt test                  # 61 tests (4 warn = known orphan keys)
   dbt snapshot              # SCD2 for employees
   dbt docs generate \\\&\\\& dbt docs serve
   ```

Or all in dependency order: `dbt build`.

## 3\. Raw tables (11)

|Domain|Tables|
|-|-|
|ecommerce|`ecommerce\\\_customers` (5.1k), `ecommerce\\\_products` (308), `ecommerce\\\_orders` (20k), `ecommerce\\\_order\\\_items` (60.8k), `ecommerce\\\_payments` (20.5k)|
|hr|`hr\\\_departments` (13), `hr\\\_employees` (815), `hr\\\_attendance` (25.3k)|
|sales|`sales\\\_reps` (61), `sales\\\_transactions` (30.2k), `sales\\\_targets` (742)|

Cross-domain link: `sales\\\_transactions.customer\\\_id / product\\\_id` → ecommerce dims.

## 4\. Dirty-data catalogue (what is broken on purpose, where it is fixed)

|Problem in raw|Example|Fixed in|
|-|-|-|
|4 mixed date formats|`2023-01-05`, `05/01/2023`, `01-05-2023`, `Jan 5, 2023`|macro `parse\\\_date`|
|Money as text|`$1,234.50`, `1234.50 USD`, `USD 1,235.00`|macro `to\\\_decimal`|
|Placeholder nulls|`''`, `NULL`, `N/A`, `unknown`|macro `clean\\\_text`|
|Case / whitespace noise|`'  john   SMITH '`|`initcap`, `trim`, regex|
|Inconsistent categories|`USA/us/U.S.`, `canceled/CANCELLED`, `CC/Credit\\\_Card`|6 mapping **seeds**|
|Invalid emails / phones|`john@`, `a b@gmail.com`, `000`|`valid\\\_email`, phone digit rule|
|Duplicate records|repeated customer / product / employee / payment / attendance rows|`qualify row\\\_number()`|
|Orphan foreign keys|order → missing customer, item → missing product, employee → dept `D99`|flags + `relationships` tests (warn)|
|Impossible values|qty `0`/`-3`/`two`, price ≤ 0, salary ≤ 0, birth 1900/2031, 2030 order dates|rules in staging, flags in marts|
|Unreliable totals|raw `line\\\_total` / `total\\\_amount` ≠ qty × price|amounts **recomputed**; `is\\\_total\\\_mismatch` flag|
|Time-logic errors|check-out before check-in, termination before hire, self-managed employee|staging validation|
|Mixed time formats|`08:55` vs `9:05 AM`|macro `parse\\\_time`|
|Quarter labels|`Q1`, `q1`, `1`, `Quarter 1`|regex in `stg\\\_sales\\\_\\\_targets`|

Prove it with `analyses/raw\\\_data\\\_quality\\\_profile.sql` (`dbt compile`, then run the output in the SQL editor).

## 5\. Models

* **Dimensions:** `dim\\\_customers` (lifetime value + segment), `dim\\\_products` (margin), `dim\\\_employees`, `dim\\\_sales\\\_reps`, `dim\\\_date`
* **Facts:** `fct\\\_orders`, `fct\\\_order\\\_items`, `fct\\\_sales\\\_transactions`, `fct\\\_attendance` (orphans kept with key `-1`)
* **Aggregates:** `agg\\\_daily\\\_revenue`, `agg\\\_monthly\\\_category\\\_revenue`, `agg\\\_rep\\\_quarterly\\\_performance` (actual vs target), `agg\\\_department\\\_headcount`
* **Macros:** `clean\\\_text, parse\\\_date, parse\\\_time, to\\\_decimal, to\\\_int, to\\\_bool, normalize\\\_gender, valid\\\_email, generate\\\_schema\\\_name`
* **Tests:** generic (unique, not\_null, accepted\_values, relationships, dbt\_utils) + 4 singular tests incl. revenue reconciliation

## 6\. Practice ideas (to make it job-ready)

1. Add `dbt source freshness` using `\\\_loaded\\\_at`.
2. Simulate an employee promotion (`UPDATE` raw salary/title) → `dbt snapshot` → inspect SCD2 rows.
3. Convert `fct\\\_order\\\_items` to `incremental` (`merge` on `order\\\_item\\\_key`).
4. Add `liquid\\\_clustering` / `Z-ORDER` on `fct\\\_orders(order\\\_date)` and compare query time.
5. Add a GitHub Actions job: `dbt build --select state:modified+`.
6. Build a Power BI star-schema report on the `marts` schema (RLS by region).

## 7\. Regenerate data

`raw\\\_data/` and `seeds/` mapping files come from `generate\\\_data.py` (run: `python generate\\\_data.py .`), a seeded generator (`random.seed(42)`), so results are reproducible.




---


---

## Data Lineage

<img src="docs/lineage.png" alt="dbt lineage" width="900">

## Orchestration

- Environments: Development (`dbt_dev_*` schemas) and Production (`marts`, `staging`, ...)
- Job: `daily_build` runs `dbt build` on Production (96 nodes: 92 pass, 4 intentional warns)
- Custom `generate_schema_name` macro keeps dev and prod data separate
