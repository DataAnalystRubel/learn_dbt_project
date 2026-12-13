{# Returns lower-cased email if it passes a basic pattern check, otherwise NULL. Avoids backslashes on purpose. #}
{% macro valid_email(column) -%}
    case
        when lower(trim({{ column }})) rlike '^[a-z0-9._%+-]+@[a-z0-9-]+([.][a-z0-9-]+)*[.][a-z]{2,}$'
            then lower(trim({{ column }}))
        else null
    end
{%- endmacro %}
