with source as (
    select * from {{ source('raw_ecommerce', 'ecommerce_orders') }}
),

statuses as (select raw_value, standard_value from {{ ref('order_status_mapping') }}),
countries as (select raw_value, standard_value from {{ ref('country_mapping') }}),

cleaned as (
    select
        upper({{ clean_text('s.order_id') }})                            as order_id,
        upper({{ clean_text('s.customer_id') }})                         as customer_id,
        {{ parse_date('s.order_date') }}                                 as order_date,
        coalesce(st.standard_value, 'Unknown')                           as order_status,
        coalesce(co.standard_value, 'Unknown')                           as shipping_country,
        {{ to_decimal('s.total_amount') }}                               as total_amount_reported,
        -- '10%', '10', '' -> 0.10 ; guard against values outside 0-100
        case when {{ to_decimal('s.discount_pct') }} between 0 and 100
             then {{ to_decimal('s.discount_pct', 5, 2) }} / 100
             else 0 end                                                  as discount_rate
    from source s
    left join statuses  st on lower(trim(s.order_status))      = st.raw_value
    left join countries co on lower(trim(s.shipping_country))  = co.raw_value
    where {{ clean_text('s.order_id') }} is not null
)

select
    *,
    (order_date > current_date()) as is_future_dated   -- 2030 dates etc.
from cleaned
qualify row_number() over (partition by order_id order by order_date desc nulls last) = 1
