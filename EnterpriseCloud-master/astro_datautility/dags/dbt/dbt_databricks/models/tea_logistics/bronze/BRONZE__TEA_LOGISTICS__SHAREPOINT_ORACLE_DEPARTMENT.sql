{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
    alias='SHAREPOINT_ORACLE_DEPARTMENT'
) }}


with source_data AS 
(
    SELECT
    _FILENAME,
    _FILEDATE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Title::STRING as ORACLE_CODE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').ORACLE_NAME_x0020_::STRING as ORACLE_NAME,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').SAP_CODE_x0020_::STRING as SAP_CODE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').SAP_NAME::STRING as SAP_NAME,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Created::STRING as CREATED,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Modified::STRING as MODIFIED,
    DataItems.value:email::STRING AS CREATEDBY,
    DataItems1.value:email::STRING AS MODIFIEDBY  
    FROM {{source('SHAREPOINT', 'DEPARTMENT')}},
    LATERAL FLATTEN (input => try_variant_get(JSONFIELD, '$["createdBy"]', 'STRING')) DataItems,
    LATERAL FLATTEN (input => try_variant_get(JSONFIELD, '$["lastModifiedBy"]', 'STRING')) DataItems1 
    WHERE _FILEDATE = (SELECT MAX(_FILEDATE) from {{ source('SHAREPOINT','DEPARTMENT') }})
)

,transform_data AS
(
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        ORACLE_CODE,
        ORACLE_NAME,
        SAP_CODE,
        SAP_NAME,
        CREATED,
        MODIFIED,
        CREATEDBY,
        MODIFIEDBY
FROM source_data
)

,type_data AS 
(
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        ORACLE_CODE,
        ORACLE_NAME,
        SAP_CODE,
        SAP_NAME,
        CREATED,
        MODIFIED,
        CREATEDBY,
        MODIFIEDBY
FROM transform_data
)

SELECT * FROM type_data