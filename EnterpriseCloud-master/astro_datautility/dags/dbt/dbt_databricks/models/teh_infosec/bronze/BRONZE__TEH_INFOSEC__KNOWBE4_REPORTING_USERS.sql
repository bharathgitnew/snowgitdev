{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='KNOWBE4_REPORTING_USERS'
) }}

with source_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["aliases"]', 'STRING') as ALIASES,
        try_variant_get(JSONFIELD, '$["archived_at"]', 'STRING') as ARCHIVED_AT,
        try_variant_get(JSONFIELD, '$["comment"]', 'STRING') as COMMENT,
        try_variant_get(JSONFIELD, '$["current_risk_score"]', 'STRING') as CURRENT_RISK_SCORE,
        try_variant_get(JSONFIELD, '$["custom_field_1"]', 'STRING') as CUSTOM_FIELD1,
        try_variant_get(JSONFIELD, '$["custom_field_2"]', 'STRING') as CUSTOM_FIELD2,
        try_variant_get(JSONFIELD, '$["department"]', 'STRING') as DEPARTMENT,
        try_variant_get(JSONFIELD, '$["division"]', 'STRING') as DIVISION,
        try_variant_get(JSONFIELD, '$["email"]', 'STRING') as EMAIL,
        try_variant_get(JSONFIELD, '$["employee_number"]', 'STRING') as EMPLOYEE_NUMBER,
        try_variant_get(JSONFIELD, '$["employee_start_date"]', 'STRING') as EMPLOYMENT_START_DATE,
        try_variant_get(JSONFIELD, '$["first_name"]', 'STRING') as FIRST_NAME,
        try_variant_get(JSONFIELD, '$["groups"]', 'STRING') as GROUPS,
        try_variant_get(JSONFIELD, '$["id"]', 'STRING') as ID,
        try_variant_get(JSONFIELD, '$["job_title"]', 'STRING') as JOB_TITLE,
        try_variant_get(JSONFIELD, '$["joined_on"]', 'STRING') as JOINED_ON,
        try_variant_get(JSONFIELD, '$["last_name"]', 'STRING') as LAST_NAME,
        try_variant_get(JSONFIELD, '$["location"]', 'STRING') as LOCATION,
        try_variant_get(JSONFIELD, '$["manager_email"]', 'STRING') as MANAGER_EMAIL,
        try_variant_get(JSONFIELD, '$["manager_name"]', 'STRING') as MANAGER_NAME,
        try_variant_get(JSONFIELD, '$["mobile_phone_number"]', 'STRING') as MOBILE_PHONE_NUMBER,
        try_variant_get(JSONFIELD, '$["organization"]', 'STRING') as ORGANIZATION,
        try_variant_get(JSONFIELD, '$["phish_prone_percentage"]', 'STRING') as PHISH_PRONE_PERCENTAGE,
        try_variant_get(JSONFIELD, '$["phone_number"]', 'STRING') as PHONE_NUMBER,
        try_variant_get(JSONFIELD, '$["provisioning_guid"]', 'STRING') as PROVISIONING_GUID,
        try_variant_get(JSONFIELD, '$["provisioning_managed"]', 'STRING') as PROVISIONING_MANAGED,
        try_variant_get(JSONFIELD, '$["status"]', 'STRING') as STATUS
    FROM {{ source("KNOWBE4", "REPORTING_USERS") }}
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["id"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["id"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["EMPLOYEE_NUMBER"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["FIRST_NAME"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["LAST_NAME"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["DEPARTMENT"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["DIVISION"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["JOB_TITLE"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["MANAGER_NAME"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["MANAGER_EMAIL"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["MOBILE_PHONE_NUMBER"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["CURRENT_RISK_SCORE"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["PHISH_PRONE_PERCENTAGE"]', 'STRING')
                                ORDER BY _filedate DESC) = 1)
)

,transform_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        ID,
        EMPLOYEE_NUMBER,
        FIRST_NAME,
        LAST_NAME,
        EMAIL,
        JOB_TITLE,
        DEPARTMENT,
        DIVISION,
        EMPLOYMENT_START_DATE,
        ORGANIZATION,
        LOCATION,
        MOBILE_PHONE_NUMBER,
        GROUPS,
        JOINED_ON,
        MANAGER_NAME,
        MANAGER_EMAIL,
        CURRENT_RISK_SCORE,
        COMMENT,
        ARCHIVED_AT,
        ALIASES,
        PHISH_PRONE_PERCENTAGE,
        PHONE_NUMBER,
        PROVISIONING_GUID,
        PROVISIONING_MANAGED,
        STATUS,
        CUSTOM_FIELD1,
        CUSTOM_FIELD2
    FROM source_data
)
,type_data as 
(
    select
        _FILENAME,
        _FILEDATE,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        ID,
        EMPLOYEE_NUMBER,
        FIRST_NAME,
        LAST_NAME,
        EMAIL,
        JOB_TITLE,
        DEPARTMENT,
        DIVISION,
        EMPLOYMENT_START_DATE,
        ORGANIZATION,
        LOCATION,
        MOBILE_PHONE_NUMBER,
        GROUPS,
        JOINED_ON,
        MANAGER_NAME,
        MANAGER_EMAIL,
        CURRENT_RISK_SCORE,
        COMMENT,
        ARCHIVED_AT,
        ALIASES,
        PHISH_PRONE_PERCENTAGE,
        PHONE_NUMBER,
        PROVISIONING_GUID,
        PROVISIONING_MANAGED,
        STATUS,
        CUSTOM_FIELD1,
        CUSTOM_FIELD2 
    from transform_data
    )
select * from type_data