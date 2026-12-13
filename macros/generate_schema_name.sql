{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}
        {{ default_schema }}
    {%- elif default_schema == 'prod' -%}
        {#- Production: only layer name (marts, staging...) -#}
        {{ custom_schema_name | trim }}
    {%- else -%}
        {#- Dev: dbt_dev_marts, dbt_dev_staging... -#}
        {{ default_schema }}_{{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}