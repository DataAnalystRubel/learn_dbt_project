with source as (
    select * from {{ source('raw_ecommerce', 'ecommerce_payments') }}
),

methods as (select raw_value, standard_value from {{ ref('payment_method_mapping') }})

select
    upper({{ clean_text('s.payment_id') }})                              as payment_id,
    upper({{ clean_text('s.order_id') }})                                as order_id,
    coalesce(m.standard_value, 'Unknown')                                as payment_method,
    {{ parse_date('s.payment_date') }}                                   as payment_date,
    {{ to_decimal('s.amount') }}                                         as amount,
    case
        when lower(trim(s.payment_status)) in ('paid', 'success')        then 'Paid'
        when lower(trim(s.payment_status)) in ('failed', 'declined')     then 'Failed'
        when lower(trim(s.payment_status)) = 'refunded'                  then 'Refunded'
        when lower(trim(s.payment_status)) = 'pending'                   then 'Pending'
        else 'Unknown'
    end                                                                  as payment_status
from source s
left join methods m on lower(trim(s.payment_method)) = m.raw_value
where {{ clean_text('s.payment_id') }} is not null
qualify row_number() over (partition by upper(trim(s.payment_id)) order by s.payment_date desc) = 1
