{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    alias='WISDOM_ES_NTS_US'
) }}

with source_data as
(
    SELECT 
    _FILEDATE,
    _FILENAME,
    try_variant_get(JSONFIELD, '$["DOC_NO"]', 'STRING') as DOC_NO,
    try_variant_get(JSONFIELD, '$["DOC_TITLE"]', 'STRING') as DOC_TITLE,
    try_variant_get(JSONFIELD, '$["ISSUE_DT"]', 'STRING') as ISSUE_DT,
    try_variant_get(JSONFIELD, '$["MODEL"]', 'STRING') as MODEL,
    try_variant_get(JSONFIELD, '$["CATEGORY"]', 'STRING') as CATEGORY,
    try_variant_get(JSONFIELD, '$["PRIORITY"]', 'STRING') as PRIORITY,
    try_variant_get(JSONFIELD, '$["EMP_NO"]', 'STRING') as EMP_NO,
    try_variant_get(JSONFIELD, '$["NAME"]', 'STRING') as NAME,
    try_variant_get(JSONFIELD, '$["READ_DT"]', 'STRING') as READ_DT

    FROM {{ source('WISDOM','WISDOM_ES_NTS_US') }}
    WHERE _FILEDATE = (
    SELECT MAX(RUN_TIME)
    FROM {{ source('WISDOM', 'CONTROLTABLE') }}
    WHERE TABLE_NAME = 'V_ES_NTS_US'
)
    
    ),


transform_data as 
(
    SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
        _FILEDATE,
        _FILENAME,
        DOC_NO,
        DOC_TITLE,
        ISSUE_DT::TIMESTAMP_NTZ as ISSUE_DT,
        MODEL,
        CATEGORY,
        PRIORITY,
        EMP_NO,
        NAME,
        READ_DT::TIMESTAMP_NTZ as READ_DT
    FROM source_data 
),
type_data as 
(
    SELECT
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        DOC_NO,
        DOC_TITLE,
        ISSUE_DT,
        MODEL,
        CATEGORY,
        PRIORITY,
        EMP_NO,
        NAME,
        READ_DT
    FROM transform_data 
)
select * from type_data