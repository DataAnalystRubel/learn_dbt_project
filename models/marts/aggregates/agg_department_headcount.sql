select
    coalesce(department_name, 'Unassigned')                            as department_name,
    count(*)                                                           as total_employees,
    count_if(employment_status = 'Active')                             as active_employees,
    count_if(employment_status in ('Terminated', 'Resigned'))          as leavers,
    round(count_if(employment_status in ('Terminated', 'Resigned')) / count(*), 4) as attrition_rate,
    round(avg(salary), 2)                                              as avg_salary,
    round(avg(tenure_years), 1)                                        as avg_tenure_years
from {{ ref('dim_employees') }}
group by coalesce(department_name, 'Unassigned')
