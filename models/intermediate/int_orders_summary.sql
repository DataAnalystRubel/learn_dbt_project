-- Grain: one row per order. Combines recomputed item totals with payments.
with items as (
    select
        order_id,
        count(*)               as item_lines,
        sum(quantity)          as units,
        sum(gross_amount)      as gross_amount,
        sum(net_amount)        as net_amount
    from {{ ref('int_order_items_enriched') }}
    where not is_orphan_order
    group by order_id
),

payments as (
    select
        order_id,
        count(*)                                                       as payment_count,
        sum(case when payment_status = 'Paid'     then amount end)     as paid_amount,
        sum(case when payment_status = 'Refunded' then amount end)     as refunded_amount
    from {{ ref('stg_ecommerce__payments') }}
    group by order_id
)

select
    o.order_id,
    o.customer_id,
    o.order_date,
    o.order_status,
    o.shipping_country,
    o.discount_rate,
    o.is_future_dated,
    o.total_amount_reported,
    coalesce(i.item_lines, 0)                                          as item_lines,
    coalesce(i.units, 0)                                               as units,
    coalesce(i.gross_amount, 0)                                        as gross_amount,
    coalesce(i.net_amount, 0)                                          as net_amount,
    coalesce(p.payment_count, 0)                                       as payment_count,
    coalesce(p.paid_amount, 0)                                         as paid_amount,
    coalesce(p.refunded_amount, 0)                                     as refunded_amount,
    -- data-quality flags kept as columns so the business can see WHY numbers differ
    (o.total_amount_reported is not null
        and abs(o.total_amount_reported - coalesce(i.net_amount, 0)) > 0.01) as is_total_mismatch,
    (p.order_id is null)                                               as has_no_payment
from {{ ref('stg_ecommerce__orders') }} o
left join items    i on o.order_id = i.order_id
left join payments p on o.order_id = p.order_id
