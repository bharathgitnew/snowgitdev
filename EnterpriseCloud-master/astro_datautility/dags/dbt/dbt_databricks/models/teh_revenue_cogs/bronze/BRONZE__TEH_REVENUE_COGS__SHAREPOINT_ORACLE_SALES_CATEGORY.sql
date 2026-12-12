{{ config(
materialized='tel_incremental'
,incremental_strategy='insert_overwrite'
,alias='SHAREPOINT_ORACLE_SALES_CATEGORY'
,transient=false
) }}


with source_data AS 
(
    SELECT
    _FILENAME,
    _FILEDATE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Title::STRING as SAP_CODE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').ORACLE_CODE::STRING as ORACLE_CODE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Created::STRING as CREATED,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Modified::STRING as MODIFIED,
    DataItems.value:email::STRING AS CREATEDBY,
    DataItems1.value:email::STRING AS MODIFIEDBY
    FROM {{source('SHAREPOINT', 'SALES_CATEGORY')}},
    LATERAL FLATTEN (input => try_variant_get(JSONFIELD, '$["createdBy"]', 'STRING')) DataItems,
    LATERAL FLATTEN (input => try_variant_get(JSONFIELD, '$["lastModifiedBy"]', 'STRING')) DataItems1 
    WHERE _FILEDATE = (SELECT MAX(_FILEDATE) from {{ source('SHAREPOINT','SALES_CATEGORY') }})
)

,transform_data AS
(
    SELECT 
        _FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        SAP_CODE,
        ORACLE_CODE,
        CREATED,
        MODIFIED,
        CREATEDBY,
        MODIFIEDBY
    FROM source_data
)

,type_data AS 
(
    SELECT 
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
		cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
		cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        SAP_CODE,
        ORACLE_CODE,
        CREATED,
        MODIFIED,
        CREATEDBY,
        MODIFIEDBY
    FROM transform_data
)

SELECT * FROM type_data