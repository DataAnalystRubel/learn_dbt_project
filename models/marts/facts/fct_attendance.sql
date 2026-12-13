-- Grain: one row per employee per working day.
select
    {{ dbt_utils.generate_surrogate_key(['a.employee_id', 'a.work_date']) }} as attendance_key,
    a.attendance_id,
    coalesce(e.employee_key, '-1')                                     as employee_key,
    a.employee_id,
    cast(date_format(a.work_date, 'yyyyMMdd') as int)                  as work_date_key,
    a.work_date,
    a.attendance_status,
    a.check_in_ts,
    a.check_out_ts,
    a.hours_worked,
    a.is_invalid_punch
from {{ ref('stg_hr__attendance') }} a
left join {{ ref('dim_employees') }} e on a.employee_id = e.employee_id
where a.work_date is not null
