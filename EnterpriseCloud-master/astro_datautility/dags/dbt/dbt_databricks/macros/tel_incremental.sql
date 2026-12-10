{#
    tel_incremental materialization for Databricks/Delta.

    Models across the project are configured with materialized='tel_incremental'
    so they don't need to be touched when the underlying engine changes. On
    Snowflake this name pointed at macros/snowflake_*.sql. Here it is a thin
    pass-through to dbt-databricks' own built-in `incremental` materialization,
    which already implements merge / insert_overwrite / append on Delta
    correctly (schema evolution, safe-create, v2 relation handling, etc.) --
    no snowflake_* macro is used or ported.
#}
{% materialization tel_incremental, adapter='databricks', supported_languages=['sql', 'python'] -%}
  {{ return(materialization_incremental_databricks()) }}
{%- endmaterialization %}
