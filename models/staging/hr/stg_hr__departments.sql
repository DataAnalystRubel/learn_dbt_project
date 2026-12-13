select
    upper({{ clean_text('department_id') }})                             as department_id,
    initcap({{ clean_text('department_name') }})                         as department_name,
    initcap({{ clean_text('location') }})                                as location,
    upper({{ clean_text('manager_id') }})                                as manager_id,
    {{ to_decimal('annual_budget', 18, 0) }}                             as annual_budget
from {{ source('raw_hr', 'hr_departments') }}
where {{ clean_text('department_id') }} is not null
qualify row_number() over (partition by upper(trim(department_id)) order by annual_budget desc nulls last) = 1
