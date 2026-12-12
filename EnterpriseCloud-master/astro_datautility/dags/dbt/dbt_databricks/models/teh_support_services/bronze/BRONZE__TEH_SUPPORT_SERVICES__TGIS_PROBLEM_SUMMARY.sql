{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='TGIS_PROBLEM_SUMMARY'
) }}


with source_data as
(
    SELECT
        try_variant_get(JSONFIELD, '$["id"]', 'STRING') AS ID,
        try_variant_get(JSONFIELD, '$["prb_mng_nm"]', 'STRING') AS PRB_MNG_NM,
        try_variant_get(JSONFIELD, '$["workflow_name_ja"]', 'STRING') AS WORKFLOW_NAME_JA,
        try_variant_get(JSONFIELD, '$["workflow_name_en"]', 'STRING') AS WORKFLOW_NAME_EN,
        try_variant_get(JSONFIELD, '$["complete_result_category"]', 'STRING') AS COMPLETE_RESULT_CATEGORY,
        try_variant_get(JSONFIELD, '$["complete_result_category_ja"]', 'STRING') AS COMPLETE_RESULT_CATEGORY_JA,
        try_variant_get(JSONFIELD, '$["complete_result_category_en"]', 'STRING') AS COMPLETE_RESULT_CATEGORY_EN,
        try_variant_get(JSONFIELD, '$["last_step_number"]', 'STRING') AS LAST_STEP_NUMBER,
        try_variant_get(JSONFIELD, '$["progress_step_number"]', 'STRING') AS PROGRESS_STEP_NUMBER,
        try_variant_get(JSONFIELD, '$["progress_step_name_ja"]', 'STRING') AS PROGRESS_STEP_NAME_JA,
        try_variant_get(JSONFIELD, '$["progress_step_name_en"]', 'STRING') AS PROGRESS_STEP_NAME_EN,
        try_variant_get(JSONFIELD, '$["input_lang"]', 'STRING') AS INPUT_LANG,
        try_variant_get(JSONFIELD, '$["system_category_id"]', 'STRING') AS SYSTEM_CATEGORY_ID,
        try_variant_get(JSONFIELD, '$["system_category_ja"]', 'STRING') AS SYSTEM_CATEGORY_JA,
        try_variant_get(JSONFIELD, '$["system_category_en"]', 'STRING') AS SYSTEM_CATEGORY_EN,
        try_variant_get(JSONFIELD, '$["system_id"]', 'STRING') AS SYSTEM_ID,
        try_variant_get(JSONFIELD, '$["system_ja"]', 'STRING') AS SYSTEM_JA,
        try_variant_get(JSONFIELD, '$["system_en"]', 'STRING') AS SYSTEM_EN,
        try_variant_get(JSONFIELD, '$["subject_ja"]', 'STRING') AS SUBJECT_JA,
        try_variant_get(JSONFIELD, '$["subject_en"]', 'STRING') AS SUBJECT_EN,
        try_variant_get(JSONFIELD, '$["content_ja"]', 'STRING') AS CONTENT_JA,
        try_variant_get(JSONFIELD, '$["content_en"]', 'STRING') AS CONTENT_EN,
        try_variant_get(JSONFIELD, '$["is_priority_id"]', 'STRING') AS IS_PRIORITY_ID,
        try_variant_get(JSONFIELD, '$["is_priority_ja"]', 'STRING') AS IS_PRIORITY_JA,
        try_variant_get(JSONFIELD, '$["is_priority_en"]', 'STRING') AS IS_PRIORITY_EN,
        try_variant_get(JSONFIELD, '$["is_priority_reason_ja"]', 'STRING') AS IS_PRIORITY_REASON_JA,
        try_variant_get(JSONFIELD, '$["is_priority_reason_en"]', 'STRING') AS IS_PRIORITY_REASON_EN,
        try_variant_get(JSONFIELD, '$["answer_deadline"]', 'STRING') AS ANSWER_DEADLINE,
        convert_timezone('UTC', 'US/Central',LEFT(((REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["delivery_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP)::TIMESTAMP_LTZ),POSITION(' -',(REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["delivery_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP)::TIMESTAMP_LTZ)-1)::TIMESTAMP_LTZ)::TIMESTAMP_NTZ AS DELIVERY_DATE,
        try_variant_get(JSONFIELD, '$["registered_telnm"]', 'STRING') AS REGISTERED_TELNM,
        try_variant_get(JSONFIELD, '$["registered_telname"]', 'STRING') AS REGISTERED_TELNAME,
        convert_timezone('UTC', 'US/Central',LEFT(((REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["registered_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP)::TIMESTAMP_LTZ),POSITION(' -',(REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["registered_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP)::TIMESTAMP_LTZ)-1)::TIMESTAMP_LTZ)::TIMESTAMP_NTZ AS REGISTERED_DATE,
        convert_timezone('UTC', 'US/Central',LEFT(((REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["updated_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP)::TIMESTAMP_LTZ),POSITION(' -',(REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["updated_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP)::TIMESTAMP_LTZ)-1)::TIMESTAMP_LTZ)::TIMESTAMP_NTZ AS UPDATED_DATE,
        _FILEDATE,
        _FILENAME
    FROM {{ source("TGIS", "PROBLEM_SUMMARY") }}
    WHERE _FILEDATE = (
        SELECT MAX(RUN_TIME)
        FROM {{ source('TGIS', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'dwh_problem_summary'
        )
    )

,transform_data as (
    SELECT
        ID,
        PRB_MNG_NM,
        WORKFLOW_NAME_JA,
        WORKFLOW_NAME_EN,
        COMPLETE_RESULT_CATEGORY,
        COMPLETE_RESULT_CATEGORY_JA,
        COMPLETE_RESULT_CATEGORY_EN,
        LAST_STEP_NUMBER,
        PROGRESS_STEP_NUMBER,
        PROGRESS_STEP_NAME_JA,
        PROGRESS_STEP_NAME_EN,
        INPUT_LANG,
        SYSTEM_CATEGORY_ID,
        SYSTEM_CATEGORY_JA,
        SYSTEM_CATEGORY_EN,
        SYSTEM_ID,
        SYSTEM_JA,
        SYSTEM_EN,
        SUBJECT_JA,
        SUBJECT_EN,
        CONTENT_JA,
        CONTENT_EN,
        IS_PRIORITY_ID,
        IS_PRIORITY_JA,
        IS_PRIORITY_EN,
        IS_PRIORITY_REASON_JA,
        IS_PRIORITY_REASON_EN,
        ANSWER_DEADLINE,
        DELIVERY_DATE,
        REGISTERED_TELNM,
        REGISTERED_TELNAME,
        REGISTERED_DATE,
        UPDATED_DATE,
        _FILEDATE,
        _FILENAME,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH
    from source_data
)

,type_data as (
    SELECT
        CAST(ID AS VARCHAR(16777216)) AS ID,
        CAST(PRB_MNG_NM AS VARCHAR(16777216)) AS PRB_MNG_NM,
        CAST(WORKFLOW_NAME_JA AS VARCHAR(16777216)) AS WORKFLOW_NAME_JA,
        CAST(WORKFLOW_NAME_EN AS VARCHAR(16777216)) AS WORKFLOW_NAME_EN,
        CAST(COMPLETE_RESULT_CATEGORY AS VARCHAR(16777216)) AS COMPLETE_RESULT_CATEGORY,
        CAST(COMPLETE_RESULT_CATEGORY_JA AS VARCHAR(16777216)) AS COMPLETE_RESULT_CATEGORY_JA,
        CAST(COMPLETE_RESULT_CATEGORY_EN AS VARCHAR(16777216)) AS COMPLETE_RESULT_CATEGORY_EN,
        CAST(LAST_STEP_NUMBER AS VARCHAR(16777216)) AS LAST_STEP_NUMBER,
        CAST(PROGRESS_STEP_NUMBER AS VARCHAR(16777216)) AS PROGRESS_STEP_NUMBER,
        CAST(PROGRESS_STEP_NAME_JA AS VARCHAR(16777216)) AS PROGRESS_STEP_NAME_JA,
        CAST(PROGRESS_STEP_NAME_EN AS VARCHAR(16777216)) AS PROGRESS_STEP_NAME_EN,
        CAST(INPUT_LANG AS VARCHAR(16777216)) AS INPUT_LANG,
        CAST(SYSTEM_CATEGORY_ID AS VARCHAR(16777216)) AS SYSTEM_CATEGORY_ID,
        CAST(SYSTEM_CATEGORY_JA AS VARCHAR(16777216)) AS SYSTEM_CATEGORY_JA,
        CAST(SYSTEM_CATEGORY_EN AS VARCHAR(16777216)) AS SYSTEM_CATEGORY_EN,
        CAST(SYSTEM_ID AS VARCHAR(16777216)) AS SYSTEM_ID,
        CAST(SYSTEM_JA AS VARCHAR(16777216)) AS SYSTEM_JA,
        CAST(SYSTEM_EN AS VARCHAR(16777216)) AS SYSTEM_EN,
        CAST(SUBJECT_JA AS VARCHAR(16777216)) AS SUBJECT_JA,
        CAST(SUBJECT_EN AS VARCHAR(16777216)) AS SUBJECT_EN,
        CAST(CONTENT_JA AS VARCHAR(16777216)) AS CONTENT_JA,
        CAST(CONTENT_EN AS VARCHAR(16777216)) AS CONTENT_EN,
        CAST(IS_PRIORITY_ID AS VARCHAR(16777216)) AS IS_PRIORITY_ID,
        CAST(IS_PRIORITY_JA AS VARCHAR(16777216)) AS IS_PRIORITY_JA,
        CAST(IS_PRIORITY_EN AS VARCHAR(16777216)) AS IS_PRIORITY_EN,
        CAST(IS_PRIORITY_REASON_JA AS VARCHAR(16777216)) AS IS_PRIORITY_REASON_JA,
        CAST(IS_PRIORITY_REASON_EN AS VARCHAR(16777216)) AS IS_PRIORITY_REASON_EN,
        CAST(ANSWER_DEADLINE AS VARCHAR(16777216)) AS ANSWER_DEADLINE,
        CAST(DELIVERY_DATE AS VARCHAR(16777216)) AS DELIVERY_DATE,
        CAST(REGISTERED_TELNM AS VARCHAR(16777216)) AS REGISTERED_TELNM,
        CAST(REGISTERED_TELNAME AS VARCHAR(16777216)) AS REGISTERED_TELNAME,
        CAST(REGISTERED_DATE AS VARCHAR(16777216)) AS REGISTERED_DATE,
        CAST(UPDATED_DATE AS VARCHAR(16777216)) AS UPDATED_DATE,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) as _FILEDATE,
		CAST(_FILENAME AS VARCHAR(16777216)) AS _FILENAME,
		CAST(AUDIT_LOG_ID AS VARCHAR(128)) AS AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
	FROM transform_data
)

SELECT * FROM type_data