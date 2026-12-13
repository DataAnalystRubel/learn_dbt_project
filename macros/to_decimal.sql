{# '$1,234.50', '1234.50 USD', 'USD 1,235', '10%' -> decimal. Strips everything except digits . - ; bad values -> NULL. #}
{% macro to_decimal(column, precision=18, scale=2) -%}
    try_cast(
        nullif(regexp_replace(trim({{ column }}), '[^0-9.-]', ''), '')
        as decimal({{ precision }}, {{ scale }})
    )
{%- endmacro %}
