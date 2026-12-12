{{ config(
    alias = 'SERVICENOW_SYS_CHOICE',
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
        try_variant_get(JSONFIELD, '$["dependent_value"]', 'STRING') as DEPENDENT_VALUE,
        try_variant_get(JSONFIELD, '$["synonyms"]', 'STRING') as SYNONYMS,
        try_variant_get(JSONFIELD, '$["language"]', 'STRING') as LANGUAGE,
        try_variant_get(JSONFIELD, '$["label"]', 'STRING') as LABEL,
        try_variant_get(JSONFIELD, '$["sys_domain_path"]', 'STRING') as SYS_DOMAIN_PATH,
        try_variant_get(JSONFIELD, '$["sys_tags"]', 'STRING') as SYS_TAGS,
        try_variant_get(JSONFIELD, '$["sequence"]', 'STRING') as SEQUENCE,
        try_variant_get(JSONFIELD, '$["inactive"]', 'STRING') as INACTIVE,
        try_variant_get(JSONFIELD, '$["hint"]', 'STRING') as HINT,
        try_variant_get(JSONFIELD, '$["sys_domain"]', 'STRING') as SYS_DOMAIN,
        try_variant_get(JSONFIELD, '$["name"]', 'STRING') as NAME,
        try_variant_get(JSONFIELD, '$["value"]', 'STRING') as VALUE,
        try_variant_get(JSONFIELD, '$["element"]', 'STRING') as ELEMENT,
    from {{ source('SERVICENOW', 'SYS_CHOICE') }} 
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
        DEPENDENT_VALUE::VARCHAR(16777216) as DEPENDENT_VALUE,
        SYNONYMS::VARCHAR(16777216) as SYNONYMS,
        LANGUAGE::VARCHAR(16777216) as LANGUAGE,
        LABEL::VARCHAR(16777216) as LABEL,
        SYS_DOMAIN_PATH::VARCHAR(16777216) as SYS_DOMAIN_PATH,
        SYS_TAGS::VARCHAR(16777216) as SYS_TAGS,
        SEQUENCE::NUMBER(38,0) as SEQUENCE,
        INACTIVE::BOOLEAN as INACTIVE,
        HINT::VARCHAR(16777216) as HINT,
        SYS_DOMAIN::VARCHAR(16777216) as SYS_DOMAIN,
        NAME::VARCHAR(16777216) as NAME,
        VALUE::VARCHAR(16777216) as VALUE,
        ELEMENT::VARCHAR(16777216) as ELEMENT,
    from transform_data
)

select * from type_data
