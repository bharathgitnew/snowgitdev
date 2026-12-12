{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='SHAREPOINT_SERVICE_OFFICE_MAPPING'
) }}


with source_data as
(
    SELECT
	    _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
	    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_0::STRING as OFFICE_CODE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Title::STRING as OFFICE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_2::STRING as REGION,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_3::STRING as REGION_GROUP,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_4::STRING as REGION_GROUP2
        from {{ source("SHAREPOINT", "SERVICE_OFFICE_MAPPING") }}
        WHERE _Filedate = (SELECT MAX(_FileDate) from {{ source("SHAREPOINT", "SERVICE_OFFICE_MAPPING") }})
    )
,transform_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
	    OFFICE_CODE,
	    OFFICE,
	    REGION,
	    REGION_GROUP,
	    REGION_GROUP2
        FROM source_data
        )
,type_data as
(
    select
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
	    OFFICE_CODE,
	    OFFICE,
	    REGION,
	    REGION_GROUP,
	    REGION_GROUP2
    from transform_data
    )
select * from type_data