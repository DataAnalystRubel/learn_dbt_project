{% snapshot snap_employees %}
{{
    config(
        target_schema = 'snapshots',
        unique_key    = 'employee_id',
        strategy      = 'check',
        check_cols    = ['department_id', 'job_title', 'salary', 'manager_id', 'employment_status']
    )
}}
-- SCD2 history of employee changes (promotion, salary revision, transfer, resignation)
select * from {{ ref('stg_hr__employees') }}
{% endsnapshot %}
