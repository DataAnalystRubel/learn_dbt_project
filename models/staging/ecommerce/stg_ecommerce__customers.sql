-- Cleans raw customers: trims/normalises text, standardises country (seed), validates email/phone, de-duplicates.
with source as (
    select * from {{ source('raw_ecommerce', 'ecommerce_customers') }}
),

countries as (
    select raw_value, standard_value from {{ ref('country_mapping') }}
),

cleaned as (
    select
        upper({{ clean_text('s.customer_id') }})                         as customer_id,
        initcap({{ clean_text('s.first_name') }})                        as first_name,
        initcap({{ clean_text('s.last_name') }})                         as last_name,
        {{ valid_email('s.email') }}                                     as email,
        -- keep last 10 digits; anything shorter is not a usable phone number
        case when length(regexp_replace(s.phone, '[^0-9]', '')) >= 10
             then right(regexp_replace(s.phone, '[^0-9]', ''), 10) end   as phone,
        coalesce(c.standard_value, 'Unknown')                            as country,
        initcap({{ clean_text('s.city') }})                              as city,
        {{ parse_date('s.signup_date') }}                                as signup_date,
        {{ normalize_gender('s.gender') }}                               as gender,
        {{ to_bool('s.is_active') }}                                     as is_active
    from source s
    left join countries c on lower(trim(s.country)) = c.raw_value
    where {{ clean_text('s.customer_id') }} is not null
)

select * from cleaned
-- duplicates: keep the record with a valid email, then the latest signup_date
qualify row_number() over (
    partition by customer_id
    order by (email is not null) desc, signup_date desc nulls last
) = 1
