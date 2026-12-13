with regions as (select raw_value, standard_value from {{ ref('region_mapping') }})

select
    upper({{ clean_text('s.rep_id') }})                                  as rep_id,
    -- collapse repeated spaces, then title-case: '  john   SMITH ' -> 'John Smith'
    initcap(regexp_replace(trim({{ clean_text('s.rep_name') }}), '[ ]+', ' ')) as rep_name,
    coalesce(r.standard_value, 'Unknown')                                as region,
    {{ valid_email('s.email') }}                                         as email,
    {{ parse_date('s.hire_date') }}                                      as hire_date,
    initcap({{ clean_text('s.manager_name') }})                          as manager_name
from {{ source('raw_sales', 'sales_reps') }} s
left join regions r on lower(trim(s.region)) = r.raw_value
where {{ clean_text('s.rep_id') }} is not null
qualify row_number() over (partition by upper(trim(s.rep_id)) order by s.hire_date desc) = 1
