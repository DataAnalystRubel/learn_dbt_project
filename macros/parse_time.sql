{# Accepts '08:55' (24h) or '9:05 AM' (12h). Returns a timestamp on a dummy date (2000-01-01). #}
{% macro parse_time(column) -%}
    coalesce(
        try_to_timestamp(concat('2000-01-01 ', trim({{ column }})), 'yyyy-MM-dd HH:mm'),
        try_to_timestamp(concat('2000-01-01 ', trim({{ column }})), 'yyyy-MM-dd h:mm a')
    )
{%- endmacro %}
