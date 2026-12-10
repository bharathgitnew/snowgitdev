{#- Ported from dbt_tel/macros/snowflake_incremental.sql unchanged: it only calls
    adapter.get_relation()/should_full_refresh(), neither of which is Snowflake-specific. -#}
{% macro is_tel_incremental() %}
    {#-- do not run introspective queries in parsing #}
    {% if not execute %}
        {{ return(False) }}
    {% else %}
        {% set relation = adapter.get_relation(this.database, this.schema, this.table) %}
        {{ return(relation is not none
                  and relation.type == 'table'
                  and not should_full_refresh()
                  and (model.config.materialized == 'incremental'
                    or model.config.materialized == 'tel_incremental'
                  )
                 ) }}
    {% endif %}
{% endmacro %}
