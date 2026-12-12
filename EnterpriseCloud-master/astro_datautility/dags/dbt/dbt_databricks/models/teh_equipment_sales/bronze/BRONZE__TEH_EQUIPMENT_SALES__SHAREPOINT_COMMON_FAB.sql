{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='SHAREPOINT_COMMON_FAB',
    transient=false    
) }}

with source_data as (
    SELECT 
        _FILEDATE,
        _FILENAME,
        _UPLOADDATE,
        try_variant_get(JSONFIELD, '$["fields"]["id"]', 'STRING') AS `ID`,
        try_variant_get(JSONFIELD, '$["fields"]["LinkTitle"]', 'STRING') AS `FAB_LINE_ID`, 
        try_variant_get(JSONFIELD, '$["fields"]["ACCOUNT_ID"]', 'STRING') AS `ACCOUNT_ID`, 
        try_variant_get(JSONFIELD, '$["fields"]["FAB_LINE_CODE"]', 'STRING') AS `FAB_LINE_CODE`,
        try_variant_get(JSONFIELD, '$["fields"]["ACCOUNT_CODE"]', 'STRING') AS `ACCOUNT_CODE`,
        try_variant_get(JSONFIELD, '$["fields"]["FAB_LINE"]', 'STRING') AS `FAB_LINE`,
        try_variant_get(JSONFIELD, '$["fields"]["FAB"]', 'STRING') AS `FAB`,
        try_variant_get(JSONFIELD, '$["fields"]["STATECODE"]', 'STRING') AS `STATECODE`,
        try_variant_get(JSONFIELD, '$["fields"]["STATUSCODE"]', 'STRING') AS `STATUSCODE`
    FROM {{ source('SHAREPOINT', 'COMMON_FAB') }}
    WHERE _UPLOADDATE = (SELECT MAX(_UPLOADDATE) FROM {{ source('SHAREPOINT', 'COMMON_FAB') }})
),

transform_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _UPLOADDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        `ID`,
        `FAB_LINE_ID`,
        `ACCOUNT_ID`,
        `FAB_LINE_CODE`,
        `ACCOUNT_CODE`,
        `FAB_LINE`,
        `FAB`,
        `STATECODE`,
        `STATUSCODE`
    FROM source_data
),

type_data as (
    SELECT
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        _FILENAME,
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        CAST(_UPLOADDATE AS TIMESTAMP_NTZ) AS _UPLOADDATE,
        `ID`,
        `FAB_LINE_ID`,
        `ACCOUNT_ID`,
        `FAB_LINE_CODE`,
        `ACCOUNT_CODE`,
        `FAB_LINE`,
        `FAB`,
        `STATECODE`,
        `STATUSCODE`
    FROM transform_data
)

SELECT * FROM type_data