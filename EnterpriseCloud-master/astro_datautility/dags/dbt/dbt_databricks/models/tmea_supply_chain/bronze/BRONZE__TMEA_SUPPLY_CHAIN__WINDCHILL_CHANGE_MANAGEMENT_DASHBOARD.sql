{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='WINDCHILL_CHANGE_MANAGEMENT_DASHBOARD',
) }}

with source_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        ECN,
        OWNER,
        TARGET_SAP_DATE,
        TIME,
        TASK,
        TASK_SUBMITTAL,
        TASK_OWNER_REVIEW,
        PENDING_APPROVERS,
        COMPLETED_APPROVERS,
        FINAL_AUDIT
    FROM {{ source('WINDCHILL', 'CHANGE_MANAGEMENT_DASHBOARD') }}
    WHERE _FILEDATE >= (select ifnull(try_to_timestamp_ntz(max(MAX_FILE_DATE), 'YYYY-MM-DD_hh_mi_ss_ff6'), '1970-01-01') from {{ source('WINDCHILL', 'CONTROLTABLE') }} where TABLE_NAME = 'CHANGE_MANAGEMENT_DASHBOARD')
),
transform_data as (
    SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        _FILEDATE,
        _FILENAME,
        ECN,
        OWNER,
        TARGET_SAP_DATE,
        TIME,
        TASK,
        TASK_SUBMITTAL,
        TASK_OWNER_REVIEW,
        PENDING_APPROVERS,
        COMPLETED_APPROVERS,
        FINAL_AUDIT
    FROM source_data
),
type_data as (
    SELECT
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        ECN,
        OWNER,
        TARGET_SAP_DATE,
        TIME,
        TASK,
        TASK_SUBMITTAL,
        TASK_OWNER_REVIEW,
        PENDING_APPROVERS,
        COMPLETED_APPROVERS,
        FINAL_AUDIT
    FROM transform_data
)
SELECT * FROM type_data