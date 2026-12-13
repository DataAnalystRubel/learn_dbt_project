-- Loads every CSV from the volume into a RAW table with ALL columns as STRING (inferSchema => false).
-- Raw layer must stay untouched: typing/cleaning happens in dbt staging, not here.
-- Prerequisite: upload the 11 CSVs from raw_data/ into /Volumes/dbt_catalog/raw_schema/raw_data/

CREATE OR REPLACE TABLE dbt_catalog.raw_schema.ecommerce_customers AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files(
  '/Volumes/dbt_catalog/raw_schema/raw_data/ecommerce_customers.csv',
  format => 'csv', header => true, inferSchema => false
);

CREATE OR REPLACE TABLE dbt_catalog.raw_schema.ecommerce_products AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files(
  '/Volumes/dbt_catalog/raw_schema/raw_data/ecommerce_products.csv',
  format => 'csv', header => true, inferSchema => false
);

CREATE OR REPLACE TABLE dbt_catalog.raw_schema.ecommerce_orders AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files(
  '/Volumes/dbt_catalog/raw_schema/raw_data/ecommerce_orders.csv',
  format => 'csv', header => true, inferSchema => false
);

CREATE OR REPLACE TABLE dbt_catalog.raw_schema.ecommerce_order_items AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files(
  '/Volumes/dbt_catalog/raw_schema/raw_data/ecommerce_order_items.csv',
  format => 'csv', header => true, inferSchema => false
);

CREATE OR REPLACE TABLE dbt_catalog.raw_schema.ecommerce_payments AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files(
  '/Volumes/dbt_catalog/raw_schema/raw_data/ecommerce_payments.csv',
  format => 'csv', header => true, inferSchema => false
);

CREATE OR REPLACE TABLE dbt_catalog.raw_schema.hr_departments AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files(
  '/Volumes/dbt_catalog/raw_schema/raw_data/hr_departments.csv',
  format => 'csv', header => true, inferSchema => false
);

CREATE OR REPLACE TABLE dbt_catalog.raw_schema.hr_employees AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files(
  '/Volumes/dbt_catalog/raw_schema/raw_data/hr_employees.csv',
  format => 'csv', header => true, inferSchema => false
);

CREATE OR REPLACE TABLE dbt_catalog.raw_schema.hr_attendance AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files(
  '/Volumes/dbt_catalog/raw_schema/raw_data/hr_attendance.csv',
  format => 'csv', header => true, inferSchema => false
);

CREATE OR REPLACE TABLE dbt_catalog.raw_schema.sales_reps AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files(
  '/Volumes/dbt_catalog/raw_schema/raw_data/sales_reps.csv',
  format => 'csv', header => true, inferSchema => false
);

CREATE OR REPLACE TABLE dbt_catalog.raw_schema.sales_transactions AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files(
  '/Volumes/dbt_catalog/raw_schema/raw_data/sales_transactions.csv',
  format => 'csv', header => true, inferSchema => false
);

CREATE OR REPLACE TABLE dbt_catalog.raw_schema.sales_targets AS
SELECT *, current_timestamp() AS _loaded_at
FROM read_files(
  '/Volumes/dbt_catalog/raw_schema/raw_data/sales_targets.csv',
  format => 'csv', header => true, inferSchema => false
);

-- Sanity check: row counts
SELECT 'ecommerce_customers' t, count(*) n FROM dbt_catalog.raw_schema.ecommerce_customers
UNION ALL SELECT 'ecommerce_products', count(*) FROM dbt_catalog.raw_schema.ecommerce_products
UNION ALL SELECT 'ecommerce_orders', count(*) FROM dbt_catalog.raw_schema.ecommerce_orders
UNION ALL SELECT 'ecommerce_order_items', count(*) FROM dbt_catalog.raw_schema.ecommerce_order_items
UNION ALL SELECT 'ecommerce_payments', count(*) FROM dbt_catalog.raw_schema.ecommerce_payments
UNION ALL SELECT 'hr_departments', count(*) FROM dbt_catalog.raw_schema.hr_departments
UNION ALL SELECT 'hr_employees', count(*) FROM dbt_catalog.raw_schema.hr_employees
UNION ALL SELECT 'hr_attendance', count(*) FROM dbt_catalog.raw_schema.hr_attendance
UNION ALL SELECT 'sales_reps', count(*) FROM dbt_catalog.raw_schema.sales_reps
UNION ALL SELECT 'sales_transactions', count(*) FROM dbt_catalog.raw_schema.sales_transactions
UNION ALL SELECT 'sales_targets', count(*) FROM dbt_catalog.raw_schema.sales_targets
;
