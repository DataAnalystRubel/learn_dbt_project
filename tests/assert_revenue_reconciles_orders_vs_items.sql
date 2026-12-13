-- Total net revenue in fct_orders must equal the sum of fct_order_items (excluding orphan orders already filtered).
with a as (select round(sum(net_amount), 2) as v from {{ ref('fct_orders') }} where item_lines > 0),
     b as (select round(sum(net_amount), 2) as v from {{ ref('fct_order_items') }})
select a.v as orders_total, b.v as items_total from a cross join b where abs(a.v - b.v) > 1
