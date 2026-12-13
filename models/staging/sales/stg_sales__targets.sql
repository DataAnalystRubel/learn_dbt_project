select
    upper({{ clean_text('rep_id') }})                                    as rep_id,
    {{ to_int('year') }}                                                 as target_year,
    -- 'Q1', 'q1', '1', 'Quarter 1' -> 1
    try_cast(regexp_extract(lower(trim(quarter)), '([1-4])', 1) as int)  as target_quarter,
    {{ to_decimal('target_amount') }}                                    as target_amount
from {{ source('raw_sales', 'sales_targets') }}
where {{ clean_text('rep_id') }} is not null
qualify row_number() over (
    partition by upper(trim(rep_id)), {{ to_int('year') }},
                 try_cast(regexp_extract(lower(trim(quarter)), '([1-4])', 1) as int)
    order by target_amount desc
) = 1
