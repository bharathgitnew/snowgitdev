{{ config(
    alias = 'SERVICENOW_LABEL',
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
        try_variant_get(JSONFIELD, '$["short_description"]', 'STRING') as SHORT_DESCRIPTION,
        try_variant_get(JSONFIELD, '$["color"]', 'STRING') as COLOR,
        try_variant_get(JSONFIELD, '$["roles"]', 'STRING') as ROLES,
        try_variant_get(JSONFIELD, '$["icon"]', 'STRING') as ICON,
        try_variant_get(JSONFIELD, '$["global"]', 'STRING') as GLOBAL,
        try_variant_get(JSONFIELD, '$["type"]', 'STRING') as TYPE,
        try_variant_get(JSONFIELD, '$["sys_class_name"]', 'STRING') as SYS_CLASS_NAME,
        try_variant_get(JSONFIELD, '$["max_entries"]', 'STRING') as MAX_ENTRIES,
        try_variant_get(JSONFIELD, '$["home_page"]', 'STRING') as HOME_PAGE,
        try_variant_get(JSONFIELD, '$["navigation"]', 'STRING') as NAVIGATION,
        try_variant_get(JSONFIELD, '$["viewable_by"]', 'STRING') as VIEWABLE_BY,
        try_variant_get(JSONFIELD, '$["sys_default"]', 'STRING') as SYS_DEFAULT,
        try_variant_get(JSONFIELD, '$["order"]', 'STRING') as ORDER_NUMBER,
        try_variant_get(JSONFIELD, '$["owner"]', 'STRING') as OWNER,
        try_variant_get(JSONFIELD, '$["active"]', 'STRING') as ACTIVE,
        try_variant_get(JSONFIELD, '$["user_list"]', 'STRING') as USER_LIST,
        try_variant_get(JSONFIELD, '$["sys_tags"]', 'STRING') as SYS_TAGS,
        try_variant_get(JSONFIELD, '$["group_list"]', 'STRING') as GROUP_LIST,
        try_variant_get(JSONFIELD, '$["background_color"]', 'STRING') as BACKGROUND_COLOR,
        try_variant_get(JSONFIELD, '$["name"]', 'STRING') as NAME,
    from {{ source('SERVICENOW', 'LABEL') }} 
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
        SHORT_DESCRIPTION::VARCHAR(16777216) as SHORT_DESCRIPTION,
        COLOR::VARCHAR(16777216) as COLOR,
        ROLES::VARCHAR(16777216) as ROLES,
        ICON::VARCHAR(16777216) as ICON,
        GLOBAL::BOOLEAN as GLOBAL,
        TYPE::VARCHAR(16777216) as TYPE,
        SYS_CLASS_NAME::VARCHAR(16777216) as SYS_CLASS_NAME,
        MAX_ENTRIES::NUMBER(38,0) as MAX_ENTRIES,
        HOME_PAGE::BOOLEAN as HOME_PAGE,
        NAVIGATION::BOOLEAN as NAVIGATION,
        VIEWABLE_BY::VARCHAR(16777216) as VIEWABLE_BY,
        SYS_DEFAULT::BOOLEAN as SYS_DEFAULT,
        ORDER_NUMBER::NUMBER(38,10) as ORDER_NUMBER,
        OWNER::VARCHAR(16777216) as OWNER,
        ACTIVE::BOOLEAN as ACTIVE,
        USER_LIST::VARCHAR(16777216) as USER_LIST,
        SYS_TAGS::VARCHAR(16777216) as SYS_TAGS,
        GROUP_LIST::VARCHAR(16777216) as GROUP_LIST,
        BACKGROUND_COLOR::VARCHAR(16777216) as BACKGROUND_COLOR,
        NAME::VARCHAR(16777216) as NAME,
    from transform_data
)

select * from type_data
