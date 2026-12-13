-- Fails if any order has negative net revenue.
select order_id, net_amount from {{ ref('fct_orders') }} where net_amount < 0
