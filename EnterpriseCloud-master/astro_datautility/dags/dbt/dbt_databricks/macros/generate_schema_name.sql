{#- Ported from dbt_tel/macros/generate_schema_name.sql unchanged: always use the
    custom schema given in dbt_project.yml's +schema config verbatim, never
    dbt's default "<target_schema>_<custom_schema>" concatenation. -#}
{% macro generate_schema_name(custom_schema_name, node) -%}

    {%- set default_schema = target.schema -%}
    {%- if custom_schema_name is none -%}

        {{ default_schema }}

    {%- else -%}

        {{ custom_schema_name | trim }}

    {%- endif -%}

{%- endmacro %}
