-- Grain: one row per valid order line (orphan orders / invalid quantities already excluded upstream).
select
    {{ dbt_utils.generate_surrogate_key(['i.order_item_id']) }}        as order_item_key,
    i.order_item_id,
    i.order_id,
    coalesce(p.product_key, '-1')                                      as product_key,
    coalesce(c.customer_key, '-1')                                     as customer_key,
    cast(date_format(i.order_date, 'yyyyMMdd') as int)                 as order_date_key,
    i.order_date,
    i.order_status,
    i.category,
    i.quantity,
    i.unit_price,
    i.gross_amount,
    i.net_amount,
    round(i.quantity * i.cost_price, 2)                                as cost_amount,
    round(i.net_amount - i.quantity * i.cost_price, 2)                 as gross_profit,
    i.is_orphan_product,
    i.is_future_dated
from {{ ref('int_order_items_enriched') }} i
left join {{ ref('dim_products') }}  p on i.product_id  = p.product_id
left join {{ ref('dim_customers') }} c on i.customer_id = c.customer_id
where not i.is_orphan_order
