with source as (
    select * from {{ source('raw_ecommerce', 'ecommerce_order_items') }}
),

cleaned as (
    select
        upper({{ clean_text('order_item_id') }})                         as order_item_id,
        upper({{ clean_text('order_id') }})                              as order_id,
        upper({{ clean_text('product_id') }})                            as product_id,
        -- words ('two') -> number, otherwise numeric parse
        coalesce(
            {{ to_int('quantity') }},
            case lower(trim(quantity))
                when 'one' then 1 when 'two' then 2 when 'three' then 3
                when 'four' then 4 when 'five' then 5 when 'six' then 6 end
        )                                                                as quantity_raw,
        {{ to_decimal('unit_price') }}                                   as unit_price,
        {{ to_decimal('line_total') }}                                   as line_total_reported
    from source
    where {{ clean_text('order_item_id') }} is not null
)

select
    *,
    case when quantity_raw > 0 then quantity_raw end as quantity   -- 0 / negative qty are invalid sales lines
from cleaned
qualify row_number() over (partition by order_item_id order by order_id) = 1
