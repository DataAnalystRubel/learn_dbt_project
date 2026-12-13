with customers as (
    select * from {{ ref('stg_ecommerce__customers') }}
),

order_stats as (
    select
        customer_id,
        count(*)                                                       as lifetime_orders,
        min(order_date)                                                as first_order_date,
        max(order_date)                                                as last_order_date,
        sum(net_amount)                                                as lifetime_net_revenue
    from {{ ref('int_orders_summary') }}
    where order_status in ('Completed', 'Shipped')
      and not is_future_dated
    group by customer_id
)

select
    {{ dbt_utils.generate_surrogate_key(['c.customer_id']) }}          as customer_key,
    c.customer_id,
    c.first_name,
    c.last_name,
    concat_ws(' ', c.first_name, c.last_name)                          as full_name,
    c.email,
    c.phone,
    c.country,
    c.city,
    c.gender,
    c.is_active,
    c.signup_date,
    coalesce(s.lifetime_orders, 0)                                     as lifetime_orders,
    s.first_order_date,
    s.last_order_date,
    coalesce(s.lifetime_net_revenue, 0)                                as lifetime_net_revenue,
    case
        when s.lifetime_orders is null        then 'Never Purchased'
        when s.lifetime_net_revenue >= 25000  then 'High Value'
        when s.lifetime_net_revenue >= 12000  then 'Mid Value'
        else 'Low Value'
    end                                                                as customer_segment
from customers c
left join order_stats s on c.customer_id = s.customer_id
