{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    alias='Prefect_Flow_Run'
) }}

with source_data as
(
    SELECT
         _Filename as _Filename
        ,_Filedate as _Filedate
        ,try_variant_get(JSONFIELD, '$["FLOW_ID"]', 'STRING') AS FLOW_ID
        ,try_variant_get(JSONFIELD, '$["ID"]', 'STRING') AS ID
        ,try_variant_get(JSONFIELD, '$["NAME"]', 'STRING') AS NAME
        ,try_variant_get(JSONFIELD, '$["START_TIME"]', 'STRING') AS START_TIME
        ,try_variant_get(JSONFIELD, '$["END_TIME"]', 'STRING') AS END_TIME
        ,try_variant_get(JSONFIELD, '$["STATE"]', 'STRING') AS STATE
        ,try_variant_get(JSONFIELD, '$["STATE_MESSAGE"]', 'STRING') AS STATE_MESSAGE
        ,try_variant_get(JSONFIELD, '$["STATE_RESULT"]', 'STRING') AS STATE_RESULT
        ,try_variant_get(JSONFIELD, '$["STATE_START_TIME"]', 'STRING') AS STATE_START_TIME
        ,try_variant_get(JSONFIELD, '$["STATE_TIMESTAMP"]', 'STRING') AS STATE_TIMESTAMP
        ,try_variant_get(JSONFIELD, '$["TENANT_ID"]', 'STRING') AS TENANT_ID
        ,try_variant_get(JSONFIELD, '$["TIMES_RESURRECTED"]', 'STRING') AS TIMES_RESURRECTED
        ,try_variant_get(JSONFIELD, '$["UPDATED"]', 'STRING') AS UPDATED
        ,try_variant_get(JSONFIELD, '$["VERSION"]', 'STRING') AS VERSION
    FROM {{ source("PREFECT", "PREFECT_FLOW_RUN") }}
)
,transform_data as
(
    SELECT
        _FILENAME as _FILENAME
        ,_FILEDATE as _FILEDATE
        ,FLOW_ID AS FLOW_ID
        ,ID AS ID
        ,NAME AS NAME
        ,START_TIME AS START_TIME
        ,END_TIME AS END_TIME
        ,STATE AS STATE
        ,STATE_MESSAGE AS STATE_MESSAGE
        ,STATE_RESULT AS STATE_RESULT
        ,STATE_START_TIME AS STATE_START_TIME
        ,STATE_TIMESTAMP AS STATE_TIMESTAMP
        ,TENANT_ID AS TENANT_ID
        ,TIMES_RESURRECTED AS TIMES_RESURRECTED
        ,UPDATED AS UPDATED
        ,VERSION AS VERSION
        ,'{{ invocation_id }}' AS Audit_Log_Id
        ,SHA2('hash_me') as _Row_Hash
    FROM source_data
)
, type_data AS
(
    SELECT
        CAST(_FILENAME AS VARCHAR(16777216))  AS _FILENAME
        ,CAST(_FILEDATE AS TIMESTAMP_NTZ)  AS _FILEDATE
        ,CAST(FLOW_ID AS VARCHAR(16777216))  AS FLOW_ID
        ,CAST(ID AS VARCHAR(16777216))  AS ID
        ,CAST(NAME AS VARCHAR(16777216))  AS NAME
        ,CAST(START_TIME AS VARCHAR(16777216))  AS START_TIME
        ,CAST(END_TIME AS VARCHAR(16777216))  AS END_TIME
        ,CAST(STATE AS VARCHAR(16777216))  AS STATE
        ,CAST(STATE_MESSAGE AS VARCHAR(16777216))  AS STATE_MESSAGE
        ,CAST(STATE_RESULT AS VARCHAR(16777216))  AS STATE_RESULT
        ,CAST(STATE_START_TIME AS VARCHAR(16777216))  AS STATE_START_TIME
        ,CAST(STATE_TIMESTAMP AS VARCHAR(16777216))  AS STATE_TIMESTAMP
        ,CAST(TENANT_ID AS VARCHAR(16777216))  AS TENANT_ID
        ,CAST(TIMES_RESURRECTED AS VARCHAR(16777216))  AS TIMES_RESURRECTED
        ,CAST(UPDATED AS VARCHAR(16777216))  AS UPDATED
        ,CAST(VERSION AS VARCHAR(16777216))  AS VERSION
        ,CAST(Audit_Log_Id AS VARCHAR(128))  AS Audit_Log_Id
        ,CAST(_Row_Hash AS VARCHAR(128))  AS _Row_Hash
    FROM transform_data
)
select * from type_data