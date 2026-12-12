{{ config(
    alias = 'SERVICENOW_LABEL_ENTRY',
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
        try_variant_get(JSONFIELD, '$["auto"]', 'STRING') as AUTO,
        try_variant_get(JSONFIELD, '$["comments"]', 'STRING') as COMMENTS,
        try_variant_get(JSONFIELD, '$["read"]', 'STRING') as READ,
        try_variant_get(JSONFIELD, '$["notify_onchange"]', 'STRING') as NOTIFY_ONCHANGE,
        try_variant_get(JSONFIELD, '$["label"]', 'STRING') as LABEL,
        try_variant_get(JSONFIELD, '$["sys_tags"]', 'STRING') as SYS_TAGS,
        try_variant_get(JSONFIELD, '$["title"]', 'STRING') as TITLE,
        try_variant_get(JSONFIELD, '$["url"]', 'STRING') as URL,
        try_variant_get(JSONFIELD, '$["table_key"]', 'STRING') as TABLE_KEY,
        try_variant_get(JSONFIELD, '$["id_display"]', 'STRING') as ID_DISPLAY,
        try_variant_get(JSONFIELD, '$["notify_when"]', 'STRING') as NOTIFY_WHEN,
        try_variant_get(JSONFIELD, '$["id_type"]', 'STRING') as ID_TYPE,
        try_variant_get(JSONFIELD, '$["reference_count"]', 'STRING') as REFERENCE_COUNT,
        try_variant_get(JSONFIELD, '$["notify_script"]', 'STRING') as NOTIFY_SCRIPT,
        try_variant_get(JSONFIELD, '$["table"]', 'STRING') as TABLE_NAME,
        try_variant_get(JSONFIELD, '$["view_name"]', 'STRING') as VIEW_NAME,
    from {{ source('SERVICENOW', 'LABEL_ENTRY') }} 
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
        AUTO::VARCHAR(16777216) as AUTO,
        COMMENTS::VARCHAR(16777216) as COMMENTS,
        READ::VARCHAR(16777216) as READ,
        NOTIFY_ONCHANGE::BOOLEAN as NOTIFY_ONCHANGE,
        LABEL::VARCHAR(16777216) as LABEL,
        SYS_TAGS::VARCHAR(16777216) as SYS_TAGS,
        TITLE::VARCHAR(16777216) as TITLE,
        URL::VARCHAR(16777216) as URL,
        TABLE_KEY::VARCHAR(16777216) as TABLE_KEY,
        ID_DISPLAY::VARCHAR(16777216) as ID_DISPLAY,
        NOTIFY_WHEN::VARCHAR(16777216) as NOTIFY_WHEN,
        ID_TYPE::VARCHAR(16777216) as ID_TYPE,
        REFERENCE_COUNT::NUMBER(38,0) as REFERENCE_COUNT,
        NOTIFY_SCRIPT::VARCHAR(16777216) as NOTIFY_SCRIPT,
        TABLE_NAME::VARCHAR(16777216) as TABLE_NAME,
        VIEW_NAME::VARCHAR(16777216) as VIEW_NAME,
    from transform_data
)

select * from type_data
