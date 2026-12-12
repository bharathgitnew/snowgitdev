{{ config(
    alias = 'SERVICENOW_TASK_SLA',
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
        try_variant_get(JSONFIELD, '$["pause_duration"]', 'STRING') as PAUSE_DURATION,
        try_variant_get(JSONFIELD, '$["pause_time"]', 'STRING') as PAUSE_TIME,
        try_variant_get(JSONFIELD, '$["timezone"]', 'STRING') as TIMEZONE,
        try_variant_get(JSONFIELD, '$["business_time_left"]', 'STRING') as BUSINESS_TIME_LEFT,
        try_variant_get(JSONFIELD, '$["duration"]', 'STRING') as DURATION,
        try_variant_get(JSONFIELD, '$["time_left"]', 'STRING') as TIME_LEFT,
        try_variant_get(JSONFIELD, '$["percentage"]', 'STRING') as PERCENTAGE,
        try_variant_get(JSONFIELD, '$["original_breach_time"]', 'STRING') as ORIGINAL_BREACH_TIME,
        try_variant_get(JSONFIELD, '$["business_percentage"]', 'STRING') as BUSINESS_PERCENTAGE,
        try_variant_get(JSONFIELD, '$["u_assigned_to"]', 'STRING') as U_ASSIGNED_TO,
        try_variant_get(JSONFIELD, '$["end_time"]', 'STRING') as END_TIME,
        try_variant_get(JSONFIELD, '$["u_assignment_group"]', 'STRING') as U_ASSIGNMENT_GROUP,
        try_variant_get(JSONFIELD, '$["active"]', 'STRING') as ACTIVE,
        try_variant_get(JSONFIELD, '$["business_pause_duration"]', 'STRING') as BUSINESS_PAUSE_DURATION,
        try_variant_get(JSONFIELD, '$["sla"]', 'STRING') as SLA,
        try_variant_get(JSONFIELD, '$["sys_tags"]', 'STRING') as SYS_TAGS,
        try_variant_get(JSONFIELD, '$["schedule"]', 'STRING') as SCHEDULE,
        try_variant_get(JSONFIELD, '$["start_time"]', 'STRING') as START_TIME,
        try_variant_get(JSONFIELD, '$["business_duration"]', 'STRING') as BUSINESS_DURATION,
        try_variant_get(JSONFIELD, '$["task"]', 'STRING') as TASK,
        try_variant_get(JSONFIELD, '$["stage"]', 'STRING') as STAGE,
        try_variant_get(JSONFIELD, '$["planned_end_time"]', 'STRING') as PLANNED_END_TIME,
        try_variant_get(JSONFIELD, '$["has_breached"]', 'STRING') as HAS_BREACHED,
    from {{ source('SERVICENOW', 'TASK_SLA') }} 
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
        PAUSE_DURATION::VARCHAR(16777216) as PAUSE_DURATION,
        convert_timezone('UTC', 'America/Chicago', PAUSE_TIME) as PAUSE_TIME,
        TIMEZONE::VARCHAR(16777216) as TIMEZONE,
        BUSINESS_TIME_LEFT::VARCHAR(16777216) as BUSINESS_TIME_LEFT,
        DURATION::VARCHAR(16777216) as DURATION,
        TIME_LEFT::VARCHAR(16777216) as TIME_LEFT,
        PERCENTAGE::VARCHAR(16777216) as PERCENTAGE,
        convert_timezone('UTC', 'America/Chicago', ORIGINAL_BREACH_TIME) as ORIGINAL_BREACH_TIME,
        BUSINESS_PERCENTAGE::VARCHAR(16777216) as BUSINESS_PERCENTAGE,
        U_ASSIGNED_TO::VARCHAR(16777216) as U_ASSIGNED_TO,
        convert_timezone('UTC', 'America/Chicago', END_TIME) as END_TIME,
        U_ASSIGNMENT_GROUP::VARCHAR(16777216) as U_ASSIGNMENT_GROUP,
        ACTIVE::BOOLEAN as ACTIVE,
        BUSINESS_PAUSE_DURATION::VARCHAR(16777216) as BUSINESS_PAUSE_DURATION,
        SLA::VARCHAR(16777216) as SLA,
        SYS_TAGS::VARCHAR(16777216) as SYS_TAGS,
        SCHEDULE::VARCHAR(16777216) as SCHEDULE,
        convert_timezone('UTC', 'America/Chicago', START_TIME) as START_TIME,
        BUSINESS_DURATION::VARCHAR(16777216) as BUSINESS_DURATION,
        TASK::VARCHAR(16777216) as TASK,
        STAGE::VARCHAR(16777216) as STAGE,
        convert_timezone('UTC', 'America/Chicago', PLANNED_END_TIME) as PLANNED_END_TIME,
        HAS_BREACHED::BOOLEAN as HAS_BREACHED,
    from transform_data
)

select * from type_data
