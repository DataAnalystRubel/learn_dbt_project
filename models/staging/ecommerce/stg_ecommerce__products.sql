with source as (
    select * from {{ source('raw_ecommerce', 'ecommerce_products') }}
),

categories as (
    select raw_value, standard_value from {{ ref('category_mapping') }}
),

cleaned as (
    select
        upper({{ clean_text('s.product_id') }})                          as product_id,
        initcap({{ clean_text('s.product_name') }})                      as product_name,
        coalesce(c.standard_value, 'Uncategorized')                      as category,
        initcap({{ clean_text('s.brand') }})                             as brand,
        -- non-positive prices are data errors -> NULL (flagged, not silently fixed)
        case when {{ to_decimal('s.unit_price') }} > 0 then {{ to_decimal('s.unit_price') }} end as unit_price,
        case when {{ to_decimal('s.cost_price') }} > 0 then {{ to_decimal('s.cost_price') }} end as cost_price,
        case when {{ to_int('s.stock_qty') }} >= 0 then {{ to_int('s.stock_qty') }} end          as stock_qty,
        {{ parse_date('s.created_at') }}                                 as created_at
    from source s
    left join categories c on lower(trim(s.category)) = c.raw_value
    where {{ clean_text('s.product_id') }} is not null
)

select
    *,
    (cost_price > unit_price) as is_negative_margin   -- cost above selling price: review with business
from cleaned
qualify row_number() over (partition by product_id order by created_at desc nulls last) = 1
