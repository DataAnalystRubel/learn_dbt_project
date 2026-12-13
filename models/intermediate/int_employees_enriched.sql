-- Grain: one row per employee, with department + manager resolved and tenure computed.
select
    e.employee_id,
    e.first_name,
    e.last_name,
    concat_ws(' ', e.first_name, e.last_name)                          as full_name,
    e.email,
    e.hire_date,
    e.termination_date,
    e.employment_status,
    e.job_title,
    e.salary,
    e.birth_date,
    e.gender,
    e.department_id,
    d.department_name,
    d.location                                                         as department_location,
    e.manager_id,
    concat_ws(' ', m.first_name, m.last_name)                          as manager_name,
    round(months_between(coalesce(e.termination_date, current_date()), e.hire_date) / 12, 1) as tenure_years,
    (e.department_id is not null and d.department_id is null)         as is_orphan_department,
    (e.manager_id     is not null and m.employee_id  is null)         as is_orphan_manager
from {{ ref('stg_hr__employees') }} e
left join {{ ref('stg_hr__departments') }} d on e.department_id = d.department_id
left join {{ ref('stg_hr__employees') }}   m on e.manager_id    = m.employee_id
