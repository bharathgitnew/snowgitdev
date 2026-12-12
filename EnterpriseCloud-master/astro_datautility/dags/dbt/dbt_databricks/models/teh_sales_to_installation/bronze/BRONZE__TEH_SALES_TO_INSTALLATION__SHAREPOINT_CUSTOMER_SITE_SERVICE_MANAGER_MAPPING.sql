{{ config(
        alias='SHAREPOINT_CUSTOMER_SITE_SERVICE_MANAGER_MAPPING',
        materialized='tel_incremental',
        incremental_strategy = 'insert_overwrite',
        transient = false
) }}

with source_data as (
    select
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Title::String as CUSTOMER_CODE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_1::String as BU,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_2::String as CC_BU_KEY,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_3::String as PRIMARY_CONTACT,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_4::String as PRIMARY_CONTACTID,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_5::String as SECONDARY_CONTACT,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_6::String as SECONDARY_CONTACTID
    from {{ source('SHAREPOINT', 'CUSTOMER_SITE_SERVICE_MANAGER_MAPPING') }} 
    where _FILEDATE = (select max(_FILEDATE) from {{ source('SHAREPOINT', 'CUSTOMER_SITE_SERVICE_MANAGER_MAPPING') }})
),

transform_data as (
    select 
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE, -- Adds column to table on full refresh.
        CUSTOMER_CODE,
        BU,
        CC_BU_KEY,
        PRIMARY_CONTACT,
        PRIMARY_CONTACTID,
        SECONDARY_CONTACT,
        SECONDARY_CONTACTID
    from source_data
),

type_data as (
    select 
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        _FILENAME,
        cast(_FILEDATE as TIMESTAMP_NTZ) as _FILEDATE,
        cast(_UPLOADDATE as TIMESTAMP_NTZ) as _UPLOADDATE,
        CUSTOMER_CODE,
        BU,
        CC_BU_KEY,
        PRIMARY_CONTACT,
        PRIMARY_CONTACTID,
        SECONDARY_CONTACT,
        SECONDARY_CONTACTID
    from transform_data
)

select * from type_data