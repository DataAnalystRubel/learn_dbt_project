-- Run in a Databricks SQL editor (compile with `dbt compile`) to PROVE the raw data is dirty.
-- Use these numbers in your README / interview stories: "found X issues, fixed with Y".
select 'customers: null/invalid email' as issue,
       count_if({{ valid_email('email') }} is null) as bad_rows, count(*) as total_rows
from {{ source('raw_ecommerce', 'ecommerce_customers') }}
union all
select 'customers: duplicate customer_id', count(*) - count(distinct customer_id), count(*)
from {{ source('raw_ecommerce', 'ecommerce_customers') }}
union all
select 'orders: unparsable order_date', count_if({{ parse_date('order_date') }} is null), count(*)
from {{ source('raw_ecommerce', 'ecommerce_orders') }}
union all
select 'orders: orphan customer_id', count(*), (select count(*) from {{ source('raw_ecommerce', 'ecommerce_orders') }})
from {{ source('raw_ecommerce', 'ecommerce_orders') }} o
where not exists (select 1 from {{ source('raw_ecommerce', 'ecommerce_customers') }} c where c.customer_id = o.customer_id)
union all
select 'order_items: quantity <= 0 or not numeric', count_if({{ to_int('quantity') }} is null or {{ to_int('quantity') }} <= 0), count(*)
from {{ source('raw_ecommerce', 'ecommerce_order_items') }}
union all
select 'employees: salary <= 0', count_if({{ to_decimal('salary') }} <= 0), count(*)
from {{ source('raw_hr', 'hr_employees') }}
union all
select 'attendance: check_out before check_in', count_if({{ parse_time('check_out') }} <= {{ parse_time('check_in') }}), count(*)
from {{ source('raw_hr', 'hr_attendance') }}
union all
select 'sales_transactions: missing/unknown rep', count_if(rep_id is null or trim(rep_id) = ''), count(*)
from {{ source('raw_sales', 'sales_transactions') }}
