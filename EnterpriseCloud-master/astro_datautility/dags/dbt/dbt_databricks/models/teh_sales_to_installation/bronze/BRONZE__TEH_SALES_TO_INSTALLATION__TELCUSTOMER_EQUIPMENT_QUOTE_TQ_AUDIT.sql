{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='TELCUSTOMER_EQUIPMENT_QUOTE_TQ_AUDIT',
    unique_key = []
) }}

with source_data as
(
    SELECT
        	_FILENAME,
        	_FILEDATE,
            try_variant_get(JSONFIELD, '$["TEL_QUOTE_ID"]', 'STRING') AS TEL_QUOTE_ID,
            try_variant_get(JSONFIELD, '$["EQUIPMENT_QUOTE_TEL_QUOTE_ID"]', 'STRING') AS EQUIPMENT_QUOTE_TEL_QUOTE_ID,
            try_variant_get(JSONFIELD, '$["EQUIPMENT_QUOTE_ID"]', 'STRING') AS EQUIPMENT_QUOTE_ID,
            try_variant_get(JSONFIELD, '$["QUOTE_AMT"]', 'STRING') AS QUOTE_AMT,
            try_variant_get(JSONFIELD, '$["QUOTE_CURRENCY"]', 'STRING') AS QUOTE_CURRENCY,
            try_variant_get(JSONFIELD, '$["LEAD_TIME"]', 'STRING') AS LEAD_TIME,
            try_variant_get(JSONFIELD, '$["LEAD_TIME_UNIT"]', 'STRING') AS LEAD_TIME_UNIT,
            try_variant_get(JSONFIELD, '$["REFERENCE_1"]', 'STRING') AS REFERENCE_1,
            try_variant_get(JSONFIELD, '$["QUOTE_SEQ"]', 'STRING') AS QUOTE_SEQ,
            try_variant_get(JSONFIELD, '$["CATEGORY"]', 'STRING') AS CATEGORY,
            try_variant_get(JSONFIELD, '$["NTE"]', 'STRING') AS NTE,
            try_variant_get(JSONFIELD, '$["QUOTE_TYPE"]', 'STRING') AS QUOTE_TYPE,
            try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
            try_variant_get(JSONFIELD, '$["ESA"]', 'STRING') AS ESA,
            try_variant_get(JSONFIELD, '$["TIERED"]', 'STRING') AS TIERED,
            try_variant_get(JSONFIELD, '$["ENTITY_REQUIRED"]', 'STRING') AS ENTITY_REQUIRED,
            try_variant_get(JSONFIELD, '$["LAST_UPDATE_BY"]', 'STRING') AS LAST_UPDATE_BY,
            REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["LAST_UPDATE_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS LAST_UPDATE_DT,
            try_variant_get(JSONFIELD, '$["ESA_LITE_CANDIDATE"]', 'STRING') AS ESA_LITE_CANDIDATE,
            try_variant_get(JSONFIELD, '$["ESA_LITE_YEAR"]', 'STRING') AS ESA_LITE_YEAR,
            try_variant_get(JSONFIELD, '$["ESA_LITE_QUARTER"]', 'STRING') AS ESA_LITE_QUARTER,
            try_variant_get(JSONFIELD, '$["ESA_LITE_COMMENTS"]', 'STRING') AS ESA_LITE_COMMENTS,
            try_variant_get(JSONFIELD, '$["ACTIVE"]', 'STRING') AS ACTIVE 
        FROM {{ source("TELCUSTOMER", "EQUIPMENT_QUOTE_TQ_AUDIT") }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TELCUSTOMER", "EQUIPMENT_QUOTE_TQ_AUDIT") }})
        )
,transform_data as
(
    SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        TEL_QUOTE_ID,
        EQUIPMENT_QUOTE_TEL_QUOTE_ID,
        EQUIPMENT_QUOTE_ID,
        QUOTE_AMT,
        QUOTE_CURRENCY,
        LEAD_TIME,
        LEAD_TIME_UNIT,
        REFERENCE_1,
        QUOTE_SEQ,
        CATEGORY,
        NTE,
        QUOTE_TYPE,
        ENTITY,
        ESA,
        TIERED,
        ENTITY_REQUIRED,
        LAST_UPDATE_BY,
        LAST_UPDATE_DT,
        ESA_LITE_CANDIDATE,
        ESA_LITE_YEAR,
        ESA_LITE_QUARTER,
        ESA_LITE_COMMENTS,
        ACTIVE
    FROM source_data
)
,type_data as 
(
    select
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        TEL_QUOTE_ID,
        EQUIPMENT_QUOTE_TEL_QUOTE_ID,
        EQUIPMENT_QUOTE_ID,
        QUOTE_AMT,
        QUOTE_CURRENCY,
        LEAD_TIME,
        LEAD_TIME_UNIT,
        REFERENCE_1,
        QUOTE_SEQ,
        CATEGORY,
        NTE,
        QUOTE_TYPE,
        ENTITY,
        ESA,
        TIERED,
        ENTITY_REQUIRED,
        LAST_UPDATE_BY,
        CAST(LAST_UPDATE_DT as TIMESTAMP_NTZ) AS LAST_UPDATE_DT,
        ESA_LITE_CANDIDATE,
        ESA_LITE_YEAR,
        ESA_LITE_QUARTER,
        ESA_LITE_COMMENTS,
        ACTIVE
    from transform_data
    )
select * from type_data