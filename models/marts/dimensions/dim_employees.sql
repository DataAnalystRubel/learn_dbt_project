select
    {{ dbt_utils.generate_surrogate_key(['employee_id']) }}            as employee_key,
    *
from {{ ref('int_employees_enriched') }}
