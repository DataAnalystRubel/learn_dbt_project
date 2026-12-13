-- Business-ready: realised revenue per day (cancelled / returned / future-dated orders excluded).
select
    order_date,
    count(distinct order_id)                                           as orders,
    sum(units)                                                         as units_sold,
    sum(gross_amount)                                                  as gross_revenue,
    sum(net_amount)                                                    as net_revenue,
    round(sum(net_amount) / count(distinct order_id), 2)               as avg_order_value
from {{ ref('fct_orders') }}
where order_status in ('Completed', 'Shipped')
  and not is_future_dated
  and order_date is not null
group by order_date
