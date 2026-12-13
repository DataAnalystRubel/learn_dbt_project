-- Grain: one row per order. Orphan customers are kept (customer_key = '-1') so revenue is never silently lost.
select
    {{ dbt_utils.generate_surrogate_key(['o.order_id']) }}             as order_key,
    o.order_id,
    coalesce(c.customer_key, '-1')                                     as customer_key,
    o.customer_id,
    cast(date_format(o.order_date, 'yyyyMMdd') as int)                 as order_date_key,
    o.order_date,
    o.order_status,
    o.shipping_country,
    o.discount_rate,
    o.item_lines,
    o.units,
    o.gross_amount,
    o.net_amount,
    o.paid_amount,
    o.refunded_amount,
    round(o.net_amount - o.paid_amount, 2)                             as unpaid_amount,
    o.total_amount_reported,
    o.is_total_mismatch,
    o.has_no_payment,
    o.is_future_dated,
    (c.customer_id is null)                                            as is_orphan_customer
from {{ ref('int_orders_summary') }} o
left join {{ ref('dim_customers') }} c on o.customer_id = c.customer_id
