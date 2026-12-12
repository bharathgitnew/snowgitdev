{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='TELCUSTOMER_CAPITAL_PO_EVENT_TRACKING',
    unique_key = []
) }}

-- Full Refresh is Records from Latest File
-- Incremental is Records from Latest File

with source_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["PO_NUMBER"]', 'STRING') AS PO_NUMBER,
        try_variant_get(JSONFIELD, '$["REV"]', 'DECIMAL(38,9)') AS REV,
        try_variant_get(JSONFIELD, '$["USERID"]', 'DECIMAL(38,9)') AS USERID,
        REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["ACTION_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS ACTION_DATE,
        try_variant_get(JSONFIELD, '$["EVENT_TYPE"]', 'STRING') AS EVENT_TYPE,
        try_variant_get(JSONFIELD, '$["OLD_STATUS"]', 'STRING') AS OLD_STATUS,
        try_variant_get(JSONFIELD, '$["NEW_STATUS"]', 'STRING') AS NEW_STATUS
        FROM {{ source("TELCUSTOMER", "CAPITAL_PO_EVENT_TRACKING") }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TELCUSTOMER", "CAPITAL_PO_EVENT_TRACKING") }})
)
,transform_data as
(
    SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID
        ,SHA2('hash_me', 256) AS _ROW_HASH
        ,source_data.PO_NUMBER
        ,source_data.REV
        ,source_data.USERID
        ,source_data.ACTION_DATE
        ,source_data.EVENT_TYPE
        ,source_data.OLD_STATUS
        ,source_data.NEW_STATUS
        FROM source_data
)
,type_data as 
(
    select
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        PO_NUMBER,
        cast(REV as NUMBER(38,0)) as REV,
        cast(USERID as NUMBER(38,0)) as USERID,
        cast(ACTION_DATE as TIMESTAMP_NTZ) as ACTION_DATE,
        EVENT_TYPE,
        OLD_STATUS,
        NEW_STATUS
    from transform_data
    )
select * from type_data