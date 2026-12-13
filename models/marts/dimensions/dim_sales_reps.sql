select
    {{ dbt_utils.generate_surrogate_key(['rep_id']) }}                 as rep_key,
    rep_id, rep_name, region, email, hire_date, manager_name
from {{ ref('stg_sales__reps') }}
