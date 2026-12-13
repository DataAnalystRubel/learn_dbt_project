{% macro normalize_gender(column) -%}
    case
        when lower(trim({{ column }})) in ('m', 'male') then 'Male'
        when lower(trim({{ column }})) in ('f', 'female') then 'Female'
        when lower(trim({{ column }})) = 'other' then 'Other'
        else 'Unknown'
    end
{%- endmacro %}
