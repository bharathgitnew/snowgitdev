{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    alias='NOW_USER'
) }}


with source_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["USER_ID"]', 'STRING') AS USER_ID,
        try_variant_get(JSONFIELD, '$["EMPLOYEE_NUMBER"]', 'STRING') AS EMPLOYEE_NUMBER,
        try_variant_get(JSONFIELD, '$["FIRST_NAME"]', 'STRING') AS FIRST_NAME,
        try_variant_get(JSONFIELD, '$["LAST_NAME"]', 'STRING') AS LAST_NAME,
        try_variant_get(JSONFIELD, '$["PHONE"]', 'STRING') AS PHONE,
        try_variant_get(JSONFIELD, '$["PHONE_EXT"]', 'STRING') AS PHONE_EXT,
        try_variant_get(JSONFIELD, '$["PAGER"]', 'STRING') AS PAGER,
        try_variant_get(JSONFIELD, '$["PAGER_PIN"]', 'STRING') AS PAGER_PIN,
        try_variant_get(JSONFIELD, '$["EMAIL"]', 'STRING') AS EMAIL,
        try_variant_get(JSONFIELD, '$["CUSTOMER_PHONE"]', 'STRING') AS CUSTOMER_PHONE,
        try_variant_get(JSONFIELD, '$["CUSTOMER_PHONE_EXT"]', 'STRING') AS CUSTOMER_PHONE_EXT,
        try_variant_get(JSONFIELD, '$["CUSTOMER_PAGER"]', 'STRING') AS CUSTOMER_PAGER,
        try_variant_get(JSONFIELD, '$["CUSTOMER_PAGER_PIN"]', 'STRING') AS CUSTOMER_PAGER_PIN,
        try_variant_get(JSONFIELD, '$["PASSWORD"]', 'STRING') AS PASSWORD,
        try_variant_get(JSONFIELD, '$["ACCOUNT_STATUS_ID"]', 'STRING') AS ACCOUNT_STATUS_ID,
        try_variant_get(JSONFIELD, '$["ACCOUNT_TYPE_ID"]', 'STRING') AS ACCOUNT_TYPE_ID,
        try_variant_get(JSONFIELD, '$["CHANGE_PASSWORD"]', 'STRING') AS CHANGE_PASSWORD,
        try_variant_get(JSONFIELD, '$["LANGUAGE_ID"]', 'STRING') AS LANGUAGE_ID,
        try_variant_get(JSONFIELD, '$["TZ_ID"]', 'STRING') AS TZ_ID,
        try_variant_get(JSONFIELD, '$["DATE_FORMAT_ID"]', 'STRING') AS DATE_FORMAT_ID,
        try_variant_get(JSONFIELD, '$["MILITARY_TIME_ID"]', 'STRING') AS MILITARY_TIME_ID,
        try_variant_get(JSONFIELD, '$["DUMMY_USER"]', 'STRING') AS DUMMY_USER,
        try_variant_get(JSONFIELD, '$["LOCK_FLG"]', 'STRING') AS LOCK_FLG,
        try_variant_get(JSONFIELD, '$["LOGIN_ERROR_DT"]', 'STRING') AS LOGIN_ERROR_DT,
        try_variant_get(JSONFIELD, '$["LOGIN_ERROR_CNT"]', 'STRING') AS LOGIN_ERROR_CNT,
        try_variant_get(JSONFIELD, '$["LAST_UPDATE_USER"]', 'STRING') AS LAST_UPDATE_USER,
        try_variant_get(JSONFIELD, '$["LAST_UPDATE_DATE"]', 'STRING') AS LAST_UPDATE_DATE
    FROM {{ source("NOW", "NOW_USER") }}
    WHERE _FILEDATE = (
        SELECT MAX(RUN_TIME)
        FROM {{ source('NOW', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'T_NOW_USER'
            ) 
)
,transform_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') AS _ROW_HASH,
        USER_ID,
        EMPLOYEE_NUMBER,
        FIRST_NAME,
        LAST_NAME,
        PHONE,
        PHONE_EXT,
        PAGER,
        PAGER_PIN,
        EMAIL,
        CUSTOMER_PHONE,
        CUSTOMER_PHONE_EXT,
        CUSTOMER_PAGER,
        CUSTOMER_PAGER_PIN,
        PASSWORD,
        ACCOUNT_STATUS_ID,
        ACCOUNT_TYPE_ID,
        CHANGE_PASSWORD,
        LANGUAGE_ID,
        TZ_ID,
        DATE_FORMAT_ID,
        MILITARY_TIME_ID,
        DUMMY_USER,
        LOCK_FLG,
        LOGIN_ERROR_DT,
        LOGIN_ERROR_CNT,
        LAST_UPDATE_USER,
        LAST_UPDATE_DATE
    FROM source_data
),

type_data as (
select
    CAST(_FILENAME AS VARCHAR(16777216)) AS _FILENAME,
    CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
    CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
    CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
    USER_ID,
    EMPLOYEE_NUMBER,
    FIRST_NAME,
    LAST_NAME,
    PHONE,
    PHONE_EXT,
    PAGER,
    PAGER_PIN,
    EMAIL,
    CUSTOMER_PHONE,
    CUSTOMER_PHONE_EXT,
    CUSTOMER_PAGER,
    CUSTOMER_PAGER_PIN,
    PASSWORD,
    ACCOUNT_STATUS_ID,
    ACCOUNT_TYPE_ID,
    CHANGE_PASSWORD,
    LANGUAGE_ID,
    TZ_ID,
    DATE_FORMAT_ID,
    MILITARY_TIME_ID,
    DUMMY_USER,
    LOCK_FLG,
    LOGIN_ERROR_DT,
    LOGIN_ERROR_CNT,
    LAST_UPDATE_USER,
    LAST_UPDATE_DATE
from transform_data
)

select * from type_data