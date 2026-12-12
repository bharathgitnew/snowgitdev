{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='KNOWBE4_REPORTING_PHISHING_SECURITY_TESTS_RECIPIENTS'
) }}

with source_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["delivered_at"]', 'STRING') as DELIVERED_AT,
        try_variant_get(JSONFIELD, '$["opened_at"]', 'STRING') as OPENED_AT,
        try_variant_get(JSONFIELD, '$["pst_id"]', 'STRING') as PST_ID,
        try_variant_get(JSONFIELD, '$["recipient_id"]', 'STRING') as RECIPIENT_ID,
        try_variant_get(JSONFIELD, '$["reported_at"]', 'STRING') as REPORTED_AT,
        try_variant_get(JSONFIELD, '$["scheduled_at"]', 'STRING') as SCHEDULED_AT,
        try_variant_get(JSONFIELD, '$["template.difficulty"]', 'STRING') as TEMPLATE_DIFFICULTY,
        try_variant_get(JSONFIELD, '$["template.id"]', 'STRING') as TEMPLATE_ID,
        try_variant_get(JSONFIELD, '$["template.name"]', 'STRING') as TEMPLATE_NAME,
        try_variant_get(JSONFIELD, '$["template.type"]', 'STRING') as TEMPLATE_TYPE,
        try_variant_get(JSONFIELD, '$["user.email"]', 'STRING') as USER_EMAIL,
        try_variant_get(JSONFIELD, '$["user.first_name"]', 'STRING') as USER_FIRST_NAME,
        try_variant_get(JSONFIELD, '$["user.id"]', 'STRING') as USER_ID,
        try_variant_get(JSONFIELD, '$["user.last_name"]', 'STRING') as USER_LAST_NAME,
        try_variant_get(JSONFIELD, '$["user.provisioning_guid"]', 'STRING') as USER_PROVISIONING_GUID,
        try_variant_get(JSONFIELD, '$["browser"]', 'STRING') as BROWSER,
        try_variant_get(JSONFIELD, '$["browser_version"]', 'STRING') as BROWSER_VERSION,
        try_variant_get(JSONFIELD, '$["clicked_at"]', 'STRING') as CLICKED_AT,
        try_variant_get(JSONFIELD, '$["ip"]', 'STRING') as IP,
        try_variant_get(JSONFIELD, '$["ip_location"]', 'STRING') as IP_LOCATION,
        try_variant_get(JSONFIELD, '$["os"]', 'STRING') as OPERATING_SYSTEM
    FROM {{ source("KNOWBE4", "REPORTING_PHISHING_SECURITY_TESTS_RECIPIENTS") }}
    WHERE JSONFIELD not like '%Resource not found%'
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["pst_id"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["recipient_id"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["user.id"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["user.first_name"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["user.last_name"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["user.provisioning_guid"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["user.email"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["template.id"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["template.name"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["template.type"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["scheduled_at"]', 'STRING')                               
                                ORDER BY _filedate DESC) = 1)
)

,transform_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        PST_ID,
        RECIPIENT_ID,
        TEMPLATE_ID,
        TEMPLATE_NAME,
        TEMPLATE_TYPE,
        TEMPLATE_DIFFICULTY,
        SCHEDULED_AT,
        USER_PROVISIONING_GUID,
        USER_ID,
        USER_FIRST_NAME,
        USER_LAST_NAME,
        USER_EMAIL,
        DELIVERED_AT,
        OPENED_AT,
        REPORTED_AT,
        BROWSER,
        BROWSER_VERSION,
        CLICKED_AT,
        IP,
        IP_LOCATION,
        OPERATING_SYSTEM
    FROM source_data
)
,type_data as 
(
    select
        _FILENAME,
        _FILEDATE,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        PST_ID,
        RECIPIENT_ID,
        TEMPLATE_ID,
        TEMPLATE_NAME,
        TEMPLATE_TYPE,
        TEMPLATE_DIFFICULTY,
        SCHEDULED_AT,
        USER_PROVISIONING_GUID,
        USER_ID,
        USER_FIRST_NAME,
        USER_LAST_NAME,
        USER_EMAIL,
        DELIVERED_AT,
        OPENED_AT,
        REPORTED_AT,
        BROWSER,
        BROWSER_VERSION,
        CLICKED_AT,
        IP,
        IP_LOCATION,
        OPERATING_SYSTEM
    from transform_data
    )
select * from type_data