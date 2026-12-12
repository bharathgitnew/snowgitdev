{{ config(
        alias='SHAREPOINT_SERVICE_CUSTOMER_MAPPING',
        materialized='tel_incremental',
        incremental_strategy = 'insert_overwrite'
) }}

with source_data as (
    select
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Title::STRING as CUSTOMER_CODE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_1::STRING as CUSTOMER_NAME_COMMON,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_2::STRING as CUSTOMER_NAME_SOURCE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_3::STRING as CUSTOMER_SHORT_NAME,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_4::STRING as SAP_CORPORATION_CODE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_5::STRING as CUSTOMER_SOURCE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_6::STRING as CUSTOMER_FLAG,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_7::STRING as CUSTOMER_FLAG2
    from {{ source('SHAREPOINT', 'CUSTOMER_MAPPING_SERVICE') }}
    where _FILEDATE = (select max(_FILEDATE) from {{ source('SHAREPOINT', 'CUSTOMER_MAPPING_SERVICE') }})
),

transform_data as (
    select
        _FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        _UPLOADDATE,        
        CUSTOMER_CODE,
        CUSTOMER_NAME_COMMON,
        CUSTOMER_NAME_SOURCE,
        CUSTOMER_SHORT_NAME,
        SAP_CORPORATION_CODE,
        CUSTOMER_SOURCE,
        CUSTOMER_FLAG,
        CUSTOMER_FLAG2
    from source_data
),

type_data as (
    select
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
		cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
		cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        _UPLOADDATE,
        CUSTOMER_CODE,
        CUSTOMER_NAME_COMMON,
        CUSTOMER_NAME_SOURCE,
        CUSTOMER_SHORT_NAME,
        SAP_CORPORATION_CODE,
        CUSTOMER_SOURCE,
        CUSTOMER_FLAG,
        CUSTOMER_FLAG2
    from transform_data
)

select * from type_data