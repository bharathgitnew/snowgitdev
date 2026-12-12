{{ config(
    alias = 'SERVICENOW_METRIC_DEFINITION',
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
        try_variant_get(JSONFIELD, '$["active"]', 'STRING') as ACTIVE,
        try_variant_get(JSONFIELD, '$["description"]', 'STRING') as DESCRIPTION,
        try_variant_get(JSONFIELD, '$["sys_tags"]', 'STRING') as SYS_TAGS,
        try_variant_get(JSONFIELD, '$["type"]', 'STRING') as TYPE,
        try_variant_get(JSONFIELD, '$["script"]', 'STRING') as SCRIPT,
        try_variant_get(JSONFIELD, '$["sys_class_name"]', 'STRING') as SYS_CLASS_NAME,
        try_variant_get(JSONFIELD, '$["number"]', 'STRING') as NUMBER,
        try_variant_get(JSONFIELD, '$["sys_package"]', 'STRING') as SYS_PACKAGE,
        try_variant_get(JSONFIELD, '$["sys_update_name"]', 'STRING') as SYS_UPDATE_NAME,
        try_variant_get(JSONFIELD, '$["field"]', 'STRING') as FIELD,
        try_variant_get(JSONFIELD, '$["name"]', 'STRING') as NAME,
        try_variant_get(JSONFIELD, '$["sys_name"]', 'STRING') as SYS_NAME,
        try_variant_get(JSONFIELD, '$["timeline"]', 'STRING') as TIMELINE,
        try_variant_get(JSONFIELD, '$["sys_scope"]', 'STRING') as SYS_SCOPE,
        try_variant_get(JSONFIELD, '$["table"]', 'STRING') as TABLE_NAME,
        try_variant_get(JSONFIELD, '$["order"]', 'STRING') as ORDER_NUMBER,
        try_variant_get(JSONFIELD, '$["sys_policy"]', 'STRING') as SYS_POLICY,
    from {{ source('SERVICENOW', 'METRIC_DEFINITION') }} 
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
        ACTIVE::BOOLEAN as ACTIVE,
        DESCRIPTION::VARCHAR(16777216) as DESCRIPTION,
        SYS_TAGS::VARCHAR(16777216) as SYS_TAGS,
        TYPE::VARCHAR(16777216) as TYPE,
        SCRIPT::VARCHAR(16777216) as SCRIPT,
        SYS_CLASS_NAME::VARCHAR(16777216) as SYS_CLASS_NAME,
        NUMBER::VARCHAR(16777216) as NUMBER,
        SYS_PACKAGE::VARCHAR(16777216) as SYS_PACKAGE,
        SYS_UPDATE_NAME::VARCHAR(16777216) as SYS_UPDATE_NAME,
        FIELD::VARCHAR(16777216) as FIELD,
        NAME::VARCHAR(16777216) as NAME,
        SYS_NAME::VARCHAR(16777216) as SYS_NAME,
        TIMELINE::BOOLEAN as TIMELINE,
        SYS_SCOPE::VARCHAR(16777216) as SYS_SCOPE,
        TABLE_NAME::VARCHAR(16777216) as TABLE_NAME,
        ORDER_NUMBER::NUMBER(38,0) as ORDER_NUMBER,
        SYS_POLICY::VARCHAR(16777216) as SYS_POLICY,
    from transform_data
)

select * from type_data
