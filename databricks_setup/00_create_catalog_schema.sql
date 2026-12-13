-- Run once in Databricks SQL editor.
-- NOTE: Unity Catalog names cannot contain spaces, so "dbt catalog" -> dbt_catalog.
-- If your workspace does not allow CREATE CATALOG (Free Edition limits), use your default catalog
-- (usually `workspace`) and change vars.raw_catalog in dbt_project.yml + catalog in profiles.yml.
CREATE CATALOG IF NOT EXISTS dbt_catalog;
CREATE SCHEMA  IF NOT EXISTS dbt_catalog.raw_schema;
-- Landing zone for the CSV files (upload via Catalog Explorer > raw_schema > raw_data > "Upload to this volume")
CREATE VOLUME  IF NOT EXISTS dbt_catalog.raw_schema.raw_data;
