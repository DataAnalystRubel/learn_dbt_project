with source as (
    select * from {{ source('raw_sales', 'sales_transactions') }}
),

channels as (select raw_value, standard_value from {{ ref('channel_mapping') }}),

cleaned as (
    select
        upper({{ clean_text('s.txn_id') }})                              as txn_id,
        upper({{ clean_text('s.rep_id') }})                              as rep_id,
        upper({{ clean_text('s.customer_id') }})                         as customer_id,
        upper({{ clean_text('s.product_id') }})                          as product_id,
        {{ parse_date('s.txn_date') }}                                   as txn_date,
        {{ to_int('s.quantity') }}                                       as quantity_raw,
        {{ to_decimal('s.unit_price') }}                                 as unit_price,
        case when {{ to_decimal('s.discount_pct') }} between 0 and 100
             then {{ to_decimal('s.discount_pct', 5, 2) }} / 100 else 0 end as discount_rate,
        {{ to_decimal('s.amount') }}                                     as amount_reported,
        coalesce(c.standard_value, 'Unknown')                            as channel,
        'USD'                                                            as currency  -- all raw variants (usd, $, US Dollar) are USD
    from source s
    left join channels c on lower(trim(s.channel)) = c.raw_value
    where {{ clean_text('s.txn_id') }} is not null
)

select
    *,
    case when quantity_raw > 0 then quantity_raw end as quantity
from cleaned
qualify row_number() over (partition by txn_id order by txn_date desc nulls last) = 1
