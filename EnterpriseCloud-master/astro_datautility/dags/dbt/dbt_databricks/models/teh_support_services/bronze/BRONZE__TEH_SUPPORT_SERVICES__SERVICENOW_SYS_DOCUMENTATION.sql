{{ config(
    alias = 'SERVICENOW_SYS_DOCUMENTATION',
    materialized = 'tel_incremental',
    incremental_strategy = 'merge',
    unique_key = ['SYS_ID'],
) }}

with source_data as (
    select
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["sys_id"]', 'VARCHAR(16777216)') as SYS_ID,
        try_variant_get(JSONFIELD, '$["sys_created_on"]', 'STRING') as SYS_CREATED_ON,
        try_variant_get(JSONFIELD, '$["sys_created_by"]', 'STRING') as SYS_CREATED_BY,
        try_variant_get(JSONFIELD, '$["sys_updated_on"]', 'STRING') as SYS_UPDATED_ON,
        try_variant_get(JSONFIELD, '$["sys_updated_by"]', 'STRING') as SYS_UPDATED_BY,
        try_variant_get(JSONFIELD, '$["sys_mod_count"]', 'STRING') as SYS_MOD_COUNT,        
        try_variant_get(JSONFIELD, '$["plural"]', 'STRING') as PLURAL,
        try_variant_get(JSONFIELD, '$["language"]', 'STRING') as LANGUAGE,
        try_variant_get(JSONFIELD, '$["label"]', 'STRING') as LABEL,
        try_variant_get(JSONFIELD, '$["sys_class_name"]', 'STRING') as SYS_CLASS_NAME,
        try_variant_get(JSONFIELD, '$["url"]', 'STRING') as URL,
        try_variant_get(JSONFIELD, '$["help"]', 'STRING') as HELP,
        try_variant_get(JSONFIELD, '$["sys_package"]', 'STRING') as SYS_PACKAGE,
        try_variant_get(JSONFIELD, '$["sys_update_name"]', 'STRING') as SYS_UPDATE_NAME,
        try_variant_get(JSONFIELD, '$["url_target"]', 'STRING') as URL_TARGET,
        try_variant_get(JSONFIELD, '$["hint"]', 'STRING') as HINT,
        try_variant_get(JSONFIELD, '$["name"]', 'STRING') as NAME,
        try_variant_get(JSONFIELD, '$["sys_name"]', 'STRING') as SYS_NAME,
        try_variant_get(JSONFIELD, '$["sys_scope"]', 'STRING') as SYS_SCOPE,
        try_variant_get(JSONFIELD, '$["element"]', 'STRING') as ELEMENT,
        try_variant_get(JSONFIELD, '$["sys_policy"]', 'STRING') as SYS_POLICY,
    from {{ source('SERVICENOW', 'SYS_DOCUMENTATION') }} 
    where _FILEDATE > ifnull((select max(_FILEDATE) from {{ this }}), '1970-01-01')
    qualify row_number() over (partition by SYS_ID order by _FILEDATE desc, _UPLOADDATE desc) = 1
),

transform_data as (
    select 
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        current_timestamp()::timestamp_ntz as _REFRESHDATE,
        *,
    from source_data
),

type_data as (
    select 
        _AUDIT_LOG_ID,
        _ROW_HASH,
        _FILEDATE,
        _REFRESHDATE,
        SYS_ID::VARCHAR(16777216) as SYS_ID,
        convert_timezone('UTC', 'America/Chicago', SYS_CREATED_ON) as SYS_CREATED_ON,
        SYS_CREATED_BY::VARCHAR(16777216) as SYS_CREATED_BY,
        convert_timezone('UTC', 'America/Chicago', SYS_UPDATED_ON) as SYS_UPDATED_ON,
        SYS_UPDATED_BY::VARCHAR(16777216) as SYS_UPDATED_BY,
        SYS_MOD_COUNT::NUMBER(38,0) as SYS_MOD_COUNT,
        PLURAL::VARCHAR(16777216) as PLURAL,
        LANGUAGE::VARCHAR(16777216) as LANGUAGE,
        LABEL::VARCHAR(16777216) as LABEL,
        SYS_CLASS_NAME::VARCHAR(16777216) as SYS_CLASS_NAME,
        URL::VARCHAR(16777216) as URL,
        HELP::VARCHAR(16777216) as HELP,
        SYS_PACKAGE::VARCHAR(16777216) as SYS_PACKAGE,
        SYS_UPDATE_NAME::VARCHAR(16777216) as SYS_UPDATE_NAME,
        URL_TARGET::VARCHAR(16777216) as URL_TARGET,
        HINT::VARCHAR(16777216) as HINT,
        NAME::VARCHAR(16777216) as NAME,
        SYS_NAME::VARCHAR(16777216) as SYS_NAME,
        SYS_SCOPE::VARCHAR(16777216) as SYS_SCOPE,
        ELEMENT::VARCHAR(16777216) as ELEMENT,
        SYS_POLICY::VARCHAR(16777216) as SYS_POLICY,
    from transform_data
)

select * from type_data
