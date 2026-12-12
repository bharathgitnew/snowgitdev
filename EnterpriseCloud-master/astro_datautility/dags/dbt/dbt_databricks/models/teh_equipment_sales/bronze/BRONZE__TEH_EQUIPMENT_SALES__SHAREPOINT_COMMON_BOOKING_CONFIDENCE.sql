{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='SHAREPOINT_COMMON_BOOKING_CONFIDENCE',
    transient=false    
) }}

with source_data as (
    SELECT 
        _FILEDATE,
        _FILENAME,
        _UPLOADDATE,
        try_variant_get(JSONFIELD, '$["fields"]["id"]', 'STRING') AS `ID`, 
        try_variant_get(JSONFIELD, '$["fields"]["LinkTitle"]', 'STRING') AS `OPTION_CODE`, 
        try_variant_get(JSONFIELD, '$["fields"]["CONFIDENCE_ORDER"]', 'STRING') AS `CONFIDENCE_ORDER`,
        try_variant_get(JSONFIELD, '$["fields"]["BOOKING_CONFIDENCE"]', 'STRING') AS `BOOKING_CONFIDENCE`,
        try_variant_get(JSONFIELD, '$["fields"]["CONFIDENCE_SHORT"]', 'STRING') AS `CONFIDENCE_SHORT`
    FROM {{ source('SHAREPOINT', 'COMMON_BOOKING_CONFIDENCE') }}
    WHERE _UPLOADDATE = (SELECT MAX(_UPLOADDATE) FROM {{ source('SHAREPOINT', 'COMMON_BOOKING_CONFIDENCE') }})
),

transform_data as (
    SELECT
       _FILEDATE,
        _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        _UPLOADDATE,
        ID,
        OPTION_CODE,
        CONFIDENCE_ORDER,
        BOOKING_CONFIDENCE,
        CONFIDENCE_SHORT
    FROM source_data
),

type_data as (
    SELECT
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        _FILENAME,
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        CAST(_UPLOADDATE AS TIMESTAMP_NTZ) AS _UPLOADDATE,
        ID,
        OPTION_CODE,
        CONFIDENCE_ORDER,
        BOOKING_CONFIDENCE,
        CONFIDENCE_SHORT
    FROM transform_data
)
SELECT * FROM type_data