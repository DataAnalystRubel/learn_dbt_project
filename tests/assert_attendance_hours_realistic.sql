-- Fails if a single day has more than 24 hours worked (bad punch parsing).
select attendance_id, hours_worked from {{ ref('fct_attendance') }} where hours_worked > 24
