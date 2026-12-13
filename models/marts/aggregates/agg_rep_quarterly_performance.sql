-- Sales rep actuals vs target per quarter.
with actuals as (
    select
        rep_id,
        txn_year                                                       as target_year,
        txn_quarter                                                    as target_quarter,
        count(*)                                                       as transactions,
        sum(net_amount)                                                as actual_amount
    from {{ ref('fct_sales_transactions') }}
    where not is_orphan_rep
    group by rep_id, txn_year, txn_quarter
)

select
    t.rep_id,
    r.rep_name,
    r.region,
    t.target_year,
    t.target_quarter,
    t.target_amount,
    coalesce(a.transactions, 0)                                        as transactions,
    coalesce(a.actual_amount, 0)                                       as actual_amount,
    round(coalesce(a.actual_amount, 0) / nullif(t.target_amount, 0), 4) as attainment_pct,
    coalesce(a.actual_amount, 0) >= t.target_amount                    as target_met
from {{ ref('stg_sales__targets') }} t
join {{ ref('dim_sales_reps') }} r on t.rep_id = r.rep_id
left join actuals a
       on t.rep_id = a.rep_id and t.target_year = a.target_year and t.target_quarter = a.target_quarter
