{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='SHAREPOINT_PURCHASE_ORDER_LEGACY',
    transient=false    
) }}

with source_data as (
    SELECT 
        try_variant_get(JSONFIELD, '$["fields"]["id"]', 'STRING') AS `ID`, 
        try_variant_get(JSONFIELD, '$["fields"]["Title"]', 'STRING') AS `FILE_NAME`, 
        try_variant_get(JSONFIELD, '$["fields"]["FILE_TYPE"]', 'STRING') AS `FILE_TYPE`,
        try_variant_get(JSONFIELD, '$["fields"]["SALES_ACCOUNT"]', 'STRING') AS `SALES_ACCOUNT`,
        try_variant_get(JSONFIELD, '$["fields"]["CREATED_DATE"]', 'STRING') AS `CREATED_DATE`,
        _FILEDATE,
        _FILENAME,
        _UPLOADDATE
    FROM {{ source('SHAREPOINT', 'SHAREPOINT_PURCHASE_ORDER_LEGACY') }}
    WHERE _UPLOADDATE = (SELECT MAX(_UPLOADDATE) FROM {{ source('SHAREPOINT', 'SHAREPOINT_PURCHASE_ORDER_LEGACY') }})
),

transform_data as (
    SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        *
    FROM source_data
),

type_data as (
    SELECT
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        _FILENAME,
        CAST(_UPLOADDATE AS TIMESTAMP_NTZ) AS _UPLOADDATE,
        ID,
        FILE_NAME,
        FILE_TYPE,
        SALES_ACCOUNT,
        CAST(CREATED_DATE AS TIMESTAMP_NTZ) AS CREATED_DATE
    FROM transform_data
)

SELECT * FROM type_data