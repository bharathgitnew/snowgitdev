{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='SHAREPOINT_ORACLE_GL_ACCOUNT',
    transient=false
) }}

with source_data AS 
(
    SELECT
    _FILENAME,
    _FILEDATE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Title::STRING as BASE_GL_TYPE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').FINANCIAL_ACCOUNT_TYPE::STRING as FINANCIAL_ACCOUNT_TYPE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').SENSITIVE_INDICATOR::STRING as SENSITIVE_INDICATOR,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').FINANCIAL_STATUTORY_CATEGORY::STRING as FINANCIAL_STATUTORY_CATEGORY,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').SAP_CODE::STRING as SAP_CODE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').SAP_ACCT_DESCRIPTION::STRING as SAP_ACCT_DESCRIPTION,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').ORACLE_CODE::STRING as ORACLE_CODE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').ORACLE_GL_ALIAS::STRING as ORACLE_GL_ALIAS,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').ORACLE_GL_PARENT::STRING as ORACLE_GL_PARENT,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Created::STRING as CREATED,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Modified::STRING as MODIFIED,
    DataItems.value:email::STRING AS CREATEDBY,
    DataItems1.value:email::STRING AS MODIFIEDBY  
    FROM {{source('SHAREPOINT', 'GL_ACCOUNT')}},
    LATERAL FLATTEN (input => try_variant_get(JSONFIELD, '$["createdBy"]', 'STRING')) DataItems,
    LATERAL FLATTEN (input => try_variant_get(JSONFIELD, '$["lastModifiedBy"]', 'STRING')) DataItems1 
    WHERE _FILEDATE = (SELECT MAX(_FILEDATE) from {{ source('SHAREPOINT','GL_ACCOUNT') }})
)

,transform_data AS
(
    SELECT 
        _FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        BASE_GL_TYPE,
        FINANCIAL_ACCOUNT_TYPE,
        SENSITIVE_INDICATOR,
        FINANCIAL_STATUTORY_CATEGORY,
        SAP_CODE,
        SAP_ACCT_DESCRIPTION,
        ORACLE_CODE,
        ORACLE_GL_ALIAS,
        ORACLE_GL_PARENT,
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
        BASE_GL_TYPE,
        FINANCIAL_ACCOUNT_TYPE,
        SENSITIVE_INDICATOR,
        FINANCIAL_STATUTORY_CATEGORY,
        SAP_CODE,
        SAP_ACCT_DESCRIPTION,
        ORACLE_CODE,
        ORACLE_GL_ALIAS,
        ORACLE_GL_PARENT,
        CREATED,
        MODIFIED,
        CREATEDBY,
        MODIFIEDBY
    FROM transform_data
)

SELECT * FROM type_data