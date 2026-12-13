with source as (
    select * from {{ source('raw_hr', 'hr_employees') }}
),

titles as (
    select raw_value, standard_value from {{ ref('job_title_mapping') }}
),

cleaned as (
    select
        upper({{ clean_text('employee_id') }})                           as employee_id,
        initcap({{ clean_text('first_name') }})                          as first_name,
        initcap({{ clean_text('last_name') }})                           as last_name,
        {{ valid_email('email') }}                                       as email,
        {{ parse_date('hire_date') }}                                    as hire_date,
        upper({{ clean_text('department_id') }})                         as department_id,
        -- 'Sr. Data Analyst' / 'SR DATA ANALYST' -> 'Senior Data Analyst' via seed; unknown titles fall back to Title Case
        coalesce(t.standard_value, initcap({{ clean_text('s.job_title') }})) as job_title,
        case when {{ to_decimal('salary') }} > 0 then {{ to_decimal('salary') }} end as salary,
        upper({{ clean_text('manager_id') }})                            as manager_id_raw,
        case
            when lower(trim(employment_status)) in ('active')                    then 'Active'
            when lower(trim(employment_status)) in ('terminated', 'fired')       then 'Terminated'
            when lower(trim(employment_status)) in ('resigned', 'resign')        then 'Resigned'
            when lower(trim(employment_status)) in ('on leave', 'on-leave')      then 'On Leave'
            else 'Unknown'
        end                                                              as employment_status,
        {{ parse_date('termination_date') }}                             as termination_date_raw,
        {{ parse_date('birth_date') }}                                   as birth_date_raw,
        {{ normalize_gender('gender') }}                                 as gender
    from source s
    left join titles t on lower(trim(s.job_title)) = t.raw_value
    where {{ clean_text('s.employee_id') }} is not null
),

validated as (
    select
        *,
        -- manager cannot be yourself
        case when manager_id_raw <> employee_id then manager_id_raw end  as manager_id,
        -- termination before hire is impossible
        case when termination_date_raw >= hire_date then termination_date_raw end as termination_date,
        -- plausible working-age range only (born after 1940, at least 16 years old)
        case when birth_date_raw between date'1940-01-01' and add_months(current_date(), -192)
             then birth_date_raw end                                     as birth_date
    from cleaned
)

select
    employee_id, first_name, last_name, email, hire_date, department_id, job_title, salary,
    manager_id, employment_status, termination_date, birth_date, gender
from validated
qualify row_number() over (partition by employee_id order by (email is not null) desc, hire_date desc nulls last) = 1
