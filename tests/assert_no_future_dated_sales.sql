{{ config(severity='warn') }}
select txn_id, txn_date from {{ ref('fct_sales_transactions') }} where txn_date > current_date()
