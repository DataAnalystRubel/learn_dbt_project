{# Handles the 4 mixed formats in the raw data. try_to_date returns NULL (never fails) on a mismatch. #}
{% macro parse_date(column) -%}
    coalesce(
        try_to_date(trim({{ column }}), 'yyyy-MM-dd'),
        try_to_date(trim({{ column }}), 'dd/MM/yyyy'),
        try_to_date(trim({{ column }}), 'MM-dd-yyyy'),
        try_to_date(trim({{ column }}), 'MMM d, yyyy')
    )
{%- endmacro %}
