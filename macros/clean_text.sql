{# Trim and convert placeholder tokens (NULL, N/A, empty ...) to a real SQL NULL. #}
{% macro clean_text(column) -%}
    case
        when lower(trim({{ column }})) in ('', 'null', 'n/a', 'na', 'none', 'nan', '-', 'unknown', 'not provided')
            then null
        else trim({{ column }})
    end
{%- endmacro %}
