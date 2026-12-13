{% macro to_int(column) -%}
    try_cast(nullif(regexp_replace(trim({{ column }}), '[^0-9-]', ''), '') as int)
{%- endmacro %}
