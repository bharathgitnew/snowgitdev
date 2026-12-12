{{ config(
        alias='SHAREPOINT_TASTYPEOFWORK',
        materialized='tel_incremental',
        incremental_strategy = 'insert_overwrite'
) }}

with source_data as (
    select
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Title::STRING as TYPE_OF_WORK,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_1::STRING as TAS_TYPE_OF_WORK,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_2::STRING as TAS_TYPE_OF_WORK_GROUP,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_3::STRING as SOURCE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_4::STRING as SERVICE_UTILIZATION_GROUP,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_5::STRING as SO_EXPECTED_IN_CRM,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_6::STRING as REVENUE_SOURCE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_7::STRING as EXPECTED_SO_SERIES,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_8::STRING as LEGACY_TYPE_OF_WORK,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_9::STRING as SERVICE_COSTING_PRODUCT_TYPE_CODE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_10::STRING as BILLABLE_CATEGORY_GROUP
    from {{ source('SHAREPOINT', 'TAS_TYPE_OF_WORK_MAPPING') }}
    where _FILEDATE = (select max(_FILEDATE) from {{ source('SHAREPOINT', 'TAS_TYPE_OF_WORK_MAPPING') }})
),

transform_data as (
    select
        _FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        _UPLOADDATE,        
        TYPE_OF_WORK,
        TAS_TYPE_OF_WORK,
        TAS_TYPE_OF_WORK_GROUP,
        SOURCE,
        SERVICE_UTILIZATION_GROUP,
        SO_EXPECTED_IN_CRM,
        REVENUE_SOURCE,
        EXPECTED_SO_SERIES,
        LEGACY_TYPE_OF_WORK,
        SERVICE_COSTING_PRODUCT_TYPE_CODE,
        BILLABLE_CATEGORY_GROUP
    from source_data
),

type_data as (
    select
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
		cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
		cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        _UPLOADDATE,        
        TYPE_OF_WORK,
        TAS_TYPE_OF_WORK,
        TAS_TYPE_OF_WORK_GROUP,
        SOURCE,
        SERVICE_UTILIZATION_GROUP,
        SO_EXPECTED_IN_CRM,
        REVENUE_SOURCE,
        EXPECTED_SO_SERIES,
        LEGACY_TYPE_OF_WORK,
        SERVICE_COSTING_PRODUCT_TYPE_CODE,
        BILLABLE_CATEGORY_GROUP
    from transform_data
)

select * from type_data