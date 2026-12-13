select
    {{ dbt_utils.generate_surrogate_key(['product_id']) }}             as product_key,
    product_id,
    product_name,
    category,
    brand,
    unit_price,
    cost_price,
    round((unit_price - cost_price) / nullif(unit_price, 0), 4)        as margin_pct,
    stock_qty,
    is_negative_margin,
    created_at
from {{ ref('stg_ecommerce__products') }}
