-- Grain: one row per valid order line. Adds order + product context and RE-COMPUTES amounts
-- (the raw line_total / total_amount columns are unreliable, so we never trust them).
with items as (
    select * from {{ ref('stg_ecommerce__order_items') }}
    where quantity is not null                       -- drop 0 / negative / unparsable quantities
),

orders as (
    select order_id, customer_id, order_date, order_status, discount_rate, is_future_dated
    from {{ ref('stg_ecommerce__orders') }}
),

products as (
    select product_id, category, unit_price as list_price, cost_price
    from {{ ref('stg_ecommerce__products') }}
)

select
    i.order_item_id,
    i.order_id,
    i.product_id,
    o.customer_id,
    o.order_date,
    o.order_status,
    o.is_future_dated,
    p.category,
    i.quantity,
    coalesce(i.unit_price, p.list_price)                                          as unit_price,
    p.cost_price,
    round(i.quantity * coalesce(i.unit_price, p.list_price), 2)                   as gross_amount,
    round(i.quantity * coalesce(i.unit_price, p.list_price) * (1 - coalesce(o.discount_rate, 0)), 2) as net_amount,
    (o.order_id   is null)                                                        as is_orphan_order,
    (p.product_id is null)                                                        as is_orphan_product
from items i
left join orders   o on i.order_id   = o.order_id
left join products p on i.product_id = p.product_id
