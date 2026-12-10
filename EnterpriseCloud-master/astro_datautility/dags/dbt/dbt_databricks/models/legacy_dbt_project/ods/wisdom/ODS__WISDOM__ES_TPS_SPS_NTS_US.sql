{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    alias='ES_TPS_SPS_NTS_US'
) }}

with source_data as
(
    SELECT 
        try_variant_get(JSONFIELD, '$["BU_NAME"]', 'STRING') as BU_NAME,
        try_variant_get(JSONFIELD, '$["CATEGORY"]', 'STRING') as CATEGORY,
        try_variant_get(JSONFIELD, '$["DOC_NO"]', 'STRING') as DOC_NO,
        try_variant_get(JSONFIELD, '$["DOC_TITLE"]', 'STRING') as DOC_TITLE,
        try_variant_get(JSONFIELD, '$["EMP_NO"]', 'STRING') as EMP_NO,
        try_variant_get(JSONFIELD, '$["ISSUE_DT"]', 'STRING') as ISSUE_DT,
        try_variant_get(JSONFIELD, '$["LANG"]', 'STRING') as LANG,
        try_variant_get(JSONFIELD, '$["MODEL"]', 'STRING') as MODEL,
        try_variant_get(JSONFIELD, '$["NAME"]', 'STRING') as NAME,
        try_variant_get(JSONFIELD, '$["PRIORITY"]', 'STRING') as PRIORITY,
        try_variant_get(JSONFIELD, '$["READ_DT"]', 'STRING') as READ_DT,
        _filedate as _FILEDATE
    FROM {{ source('WISDOM','ES_TPS_SPS_NTS_US') }}
    
    WHERE _FILEDATE = (
    SELECT MAX(RUN_TIME)
    FROM {{ source('WISDOM', 'CONTROLTABLE') }}
    WHERE TABLE_NAME = 'V_ES_TPS_SPS_NTS_US'
)
    
    ),

transform_data as 
(
    SELECT
        _FILEDATE as _FILEDATE,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
            BU_NAME as BU_NAME,
        CATEGORY as CATEGORY,
        DOC_NO as DOC_NO,
        DOC_TITLE as DOC_TITLE,
        EMP_NO as EMP_NO,
        ISSUE_DT::TIMESTAMP_NTZ as ISSUE_DT,
        LANG as LANG,
        MODEL as MODEL,
        NAME as NAME,
        PRIORITY as PRIORITY,
        READ_DT::TIMESTAMP_NTZ as READ_DT
    FROM source_data 
),
type_data as 
(
    SELECT
        _FILEDATE,
        AUDIT_LOG_ID,
        _ROW_HASH,
        BU_NAME,
        CATEGORY,
        DOC_NO,
        DOC_TITLE,
        EMP_NO,
        ISSUE_DT,
        LANG,
        MODEL,
        NAME,
        PRIORITY,
        READ_DT
    FROM transform_data 
)
select * from type_data