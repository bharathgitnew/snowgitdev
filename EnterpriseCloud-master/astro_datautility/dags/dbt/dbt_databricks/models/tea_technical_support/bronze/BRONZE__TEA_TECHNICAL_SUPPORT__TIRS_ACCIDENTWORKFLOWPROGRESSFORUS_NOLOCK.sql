{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='TIRS_ACCIDENTWORKFLOWPROGRESSFORUS_NOLOCK'
) }}


WITH SOURCE_DATA AS 
(
    SELECT
        _FILEDATE,
        _FILENAME,
        try_variant_get(JSONFIELD, '$["TIRSNo"]', 'STRING') as `TIRSNo`,
        try_variant_get(JSONFIELD, '$["TaskName"]', 'STRING') as `TaskName`,
        try_variant_get(JSONFIELD, '$["RecipientTo"]', 'STRING') as `RecipientTo`,
        try_variant_get(JSONFIELD, '$["RecipientCc"]', 'STRING') as `RecipientCc`,
        try_variant_get(JSONFIELD, '$["PerformedBy"]', 'STRING') as `PerformedBy`,
        try_variant_get(JSONFIELD, '$["ExecutionDate"]', 'STRING') as `ExecutionDate`,
        try_variant_get(JSONFIELD, '$["CompanyId"]', 'STRING') as `CompanyId`
    FROM {{ source("TIRS", "ACCIDENTWORKFLOWPROGRESSFORUS_NOLOCK") }} 
    WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('TIRS', 'ACCIDENTWORKFLOWPROGRESSFORUS_NOLOCK') }})
)

,TRANSFORM_DATA AS (
    SELECT
        _FILEDATE as _FILEDATE,
        _FILENAME as _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        `TIRSNo` as TIRS_NO,
        `TaskName` as TASK_NAME,
        `RecipientTo` as RECIPIENT_TO,
        `RecipientCc` as RECIPIENT_CC,
        `PerformedBy` as PERFORMED_BY,
        convert_timezone('UTC', 'US/Central',LEFT(((REGEXP_REPLACE(`ExecutionDate`, '\/Date\\(|\\)\/', '')::TIMESTAMP)::TIMESTAMP_LTZ),POSITION(' -',(REGEXP_REPLACE(`ExecutionDate`, '\/Date\\(|\\)\/', '')::TIMESTAMP)::TIMESTAMP_LTZ)-1)::TIMESTAMP_LTZ)::STRING AS EXECUTION_DATE,
        `CompanyId` as COMPANY_ID
    FROM SOURCE_DATA 
)

,TYPE_DATA as 
(
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
        TIRS_NO,
        TASK_NAME,
        RECIPIENT_TO,
        RECIPIENT_CC,
        PERFORMED_BY,
        EXECUTION_DATE,
        COMPANY_ID
FROM TRANSFORM_DATA
)
SELECT * FROM TYPE_DATA