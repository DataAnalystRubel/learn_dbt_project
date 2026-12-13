-- Grain: one row per sales transaction (B2B/rep channel). Amount is RECOMPUTED, the raw one is only kept for audit.
select
    {{ dbt_utils.generate_surrogate_key(['t.txn_id']) }}               as txn_key,
    t.txn_id,
    coalesce(r.rep_key, '-1')                                          as rep_key,
    t.rep_id,
    coalesce(c.customer_key, '-1')                                     as customer_key,
    coalesce(p.product_key, '-1')                                      as product_key,
    cast(date_format(t.txn_date, 'yyyyMMdd') as int)                   as txn_date_key,
    t.txn_date,
    year(t.txn_date)                                                   as txn_year,
    quarter(t.txn_date)                                                as txn_quarter,
    t.channel,
    t.currency,
    t.quantity,
    t.unit_price,
    t.discount_rate,
    round(t.quantity * t.unit_price * (1 - t.discount_rate), 2)        as net_amount,
    t.amount_reported,
    abs(t.amount_reported - round(t.quantity * t.unit_price * (1 - t.discount_rate), 2)) > 0.01 as is_amount_mismatch,
    (t.rep_id is null or r.rep_id is null)                             as is_orphan_rep
from {{ ref('stg_sales__transactions') }} t
left join {{ ref('dim_sales_reps') }} r on t.rep_id      = r.rep_id
left join {{ ref('dim_customers') }}  c on t.customer_id = c.customer_id
left join {{ ref('dim_products') }}   p on t.product_id  = p.product_id
where t.quantity is not null and t.txn_date is not null
