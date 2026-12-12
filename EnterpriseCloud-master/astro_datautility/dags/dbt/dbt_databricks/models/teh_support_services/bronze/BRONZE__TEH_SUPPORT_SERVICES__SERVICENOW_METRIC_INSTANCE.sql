{{ config(
    alias = 'SERVICENOW_METRIC_INSTANCE',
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
        try_variant_get(JSONFIELD, '$["start"]', 'STRING') as START_DATETIME,
        try_variant_get(JSONFIELD, '$["calculation_complete"]', 'STRING') as CALCULATION_COMPLETE,
        try_variant_get(JSONFIELD, '$["duration"]', 'STRING') as DURATION,
        try_variant_get(JSONFIELD, '$["business_duration"]', 'STRING') as BUSINESS_DURATION,
        try_variant_get(JSONFIELD, '$["field"]', 'STRING') as FIELD,
        try_variant_get(JSONFIELD, '$["u_task"]', 'STRING') as U_TASK,
        try_variant_get(JSONFIELD, '$["field_value"]', 'STRING') as FIELD_VALUE,
        try_variant_get(JSONFIELD, '$["definition"]', 'STRING') as DEFINITION,
        try_variant_get(JSONFIELD, '$["end"]', 'STRING') as END_DATETIME,
        try_variant_get(JSONFIELD, '$["id"]', 'STRING') as ID,
        try_variant_get(JSONFIELD, '$["value"]', 'STRING') as VALUE,
        try_variant_get(JSONFIELD, '$["table"]', 'STRING') as TABLE_NAME,
    from {{ source('SERVICENOW', 'METRIC_INSTANCE') }} 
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
        convert_timezone('UTC', 'America/Chicago', START_DATETIME) as START_DATETIME,
        CALCULATION_COMPLETE::BOOLEAN as CALCULATION_COMPLETE,
        DURATION::VARCHAR(16777216) as DURATION,
        BUSINESS_DURATION::VARCHAR(16777216) as BUSINESS_DURATION,
        FIELD::VARCHAR(16777216) as FIELD,
        U_TASK::VARCHAR(16777216) as U_TASK,
        FIELD_VALUE::VARCHAR(16777216) as FIELD_VALUE,
        DEFINITION::VARCHAR(16777216) as DEFINITION,
        convert_timezone('UTC', 'America/Chicago', END_DATETIME) as END_DATETIME,
        ID::VARCHAR(16777216) as ID,
        VALUE::VARCHAR(16777216) as VALUE,
        TABLE_NAME::VARCHAR(16777216) as TABLE_NAME,
    from transform_data
)

select * from type_data
