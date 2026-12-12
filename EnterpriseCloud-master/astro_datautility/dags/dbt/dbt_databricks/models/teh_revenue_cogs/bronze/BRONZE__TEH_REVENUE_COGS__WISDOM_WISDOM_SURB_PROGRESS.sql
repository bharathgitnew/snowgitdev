{{ config(
        materialized='tel_incremental'    ,
    incremental_strategy='insert_overwrite'    ,
    alias='WISDOM_WISDOM_SURB_PROGRESS'    
) }}

with source_data as
(
    SELECT 
        try_variant_get(JSONFIELD, '$["ACK_DT"]', 'STRING') as ACK_DT,
        try_variant_get(JSONFIELD, '$["ACK_EMP_NO"]', 'STRING') as ACK_EMP_NO,
        try_variant_get(JSONFIELD, '$["ACTUAL_COMMENT"]', 'STRING') as ACTUAL_COMMENT,
        try_variant_get(JSONFIELD, '$["ACTUAL_END"]', 'STRING') as ACTUAL_END,
        try_variant_get(JSONFIELD, '$["ACTUAL_START"]', 'STRING') as ACTUAL_START,
        try_variant_get(JSONFIELD, '$["COMMENT_CTG_ID"]', 'STRING') as COMMENT_CTG_ID,
        try_variant_get(JSONFIELD, '$["DAYS"]', 'DECIMAL(38,9)') as DAYS,
        try_variant_get(JSONFIELD, '$["MAC_ID"]', 'STRING') as MAC_ID,
        try_variant_get(JSONFIELD, '$["MASTER_ID"]', 'STRING') as MASTER_ID,
        try_variant_get(JSONFIELD, '$["NAME"]', 'STRING') as NAME,
        try_variant_get(JSONFIELD, '$["NAME_J"]', 'STRING') as NAME_J,
        try_variant_get(JSONFIELD, '$["STARTUP_TYPE"]', 'STRING') as STARTUP_TYPE,
        try_variant_get(JSONFIELD, '$["TARGET_COMMENT"]', 'STRING') as TARGET_COMMENT,
        try_variant_get(JSONFIELD, '$["TARGET_END"]', 'STRING') as TARGET_END,
        try_variant_get(JSONFIELD, '$["TARGET_START"]', 'STRING') as TARGET_START,
        try_variant_get(JSONFIELD, '$["TASK_ID"]', 'STRING') as TASK_ID,
        try_variant_get(JSONFIELD, '$["TYPE"]', 'STRING') as TYPE,
        _FILEDATE,
        _FILENAME
    FROM {{ source('WISDOM','WISDOM_SURB_PROGRESS') }}
    WHERE _FILEDATE = (
    SELECT MAX(RUN_TIME)
    FROM {{ source('WISDOM', 'CONTROLTABLE') }}
    WHERE TABLE_NAME = 'WISDOM_SURB_PROGRESS'
)

),

transform_data as 
(
    SELECT
        _FILEDATE,
        _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        ACK_DT::DATE as ACK_DT,
        ACK_EMP_NO as ACK_EMP_NO,
        ACTUAL_COMMENT as ACTUAL_COMMENT,
        ACTUAL_END::DATE as ACTUAL_END,
        ACTUAL_START::DATE as ACTUAL_START,
        COMMENT_CTG_ID as COMMENT_CTG_ID,
        DAYS as DAYS,
        MAC_ID as MAC_ID,
        MASTER_ID as MASTER_ID,
        NAME as NAME,
        NAME_J as NAME_J,
        STARTUP_TYPE as STARTUP_TYPE,
        TARGET_COMMENT as TARGET_COMMENT,
        TARGET_END::DATE as TARGET_END,
        TARGET_START::DATE as TARGET_START,
        TASK_ID as TASK_ID,
        TYPE as TYPE
    FROM source_data 
),
type_data as 
(
    SELECT
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
		cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
		cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        ACK_DT,
        ACK_EMP_NO,
        ACTUAL_COMMENT,
        ACTUAL_END,
        ACTUAL_START,
        COMMENT_CTG_ID,
        DAYS,
        MAC_ID,
        MASTER_ID,
        NAME,
        NAME_J,
        STARTUP_TYPE,
        TARGET_COMMENT,
        TARGET_END,
        TARGET_START,
        TASK_ID,
        TYPE
    FROM transform_data 
)
select * from type_data