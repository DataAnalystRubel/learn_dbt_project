select
    date_trunc('month', order_date)                                    as order_month,
    category,
    count(distinct order_id)                                           as orders,
    sum(quantity)                                                      as units_sold,
    sum(net_amount)                                                    as net_revenue,
    sum(gross_profit)                                                  as gross_profit,
    round(sum(gross_profit) / nullif(sum(net_amount), 0), 4)           as profit_margin
from {{ ref('fct_order_items') }}
where order_status in ('Completed', 'Shipped')
  and not is_future_dated
  and order_date is not null
group by date_trunc('month', order_date), category
