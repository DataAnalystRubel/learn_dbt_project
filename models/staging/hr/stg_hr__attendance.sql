with source as (
    select * from {{ source('raw_hr', 'hr_attendance') }}
),

cleaned as (
    select
        upper({{ clean_text('attendance_id') }})                         as attendance_id,
        upper({{ clean_text('employee_id') }})                           as employee_id,
        {{ parse_date('work_date') }}                                    as work_date,
        {{ parse_time('check_in') }}                                     as check_in_ts,
        {{ parse_time('check_out') }}                                    as check_out_ts,
        case
            when lower(trim(status)) in ('p', 'present')                 then 'Present'
            when lower(trim(status)) in ('a', 'absent')                  then 'Absent'
            when lower(trim(status)) in ('l', 'leave')                   then 'Leave'
            when lower(trim(status)) in ('wfh', 'remote')                then 'Remote'
            else 'Unknown'
        end                                                              as attendance_status
    from source
    where {{ clean_text('attendance_id') }} is not null
)

select
    attendance_id, employee_id, work_date, check_in_ts, check_out_ts, attendance_status,
    -- only compute hours when both punches exist and are in the right order
    case when check_out_ts > check_in_ts
         then round((unix_timestamp(check_out_ts) - unix_timestamp(check_in_ts)) / 3600.0, 2) end as hours_worked,
    (check_out_ts is not null and check_out_ts <= check_in_ts)           as is_invalid_punch
from cleaned
-- same employee + day punched twice (e.g. ATT-001 and ATT-001-DUP): keep the first id
qualify row_number() over (partition by employee_id, work_date order by attendance_id) = 1
