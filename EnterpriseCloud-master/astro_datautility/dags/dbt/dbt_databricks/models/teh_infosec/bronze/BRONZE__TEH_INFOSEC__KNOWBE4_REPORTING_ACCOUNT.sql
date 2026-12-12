{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='KNOWBE4_REPORTING_ACCOUNT'
) }}

with source_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["name"]', 'STRING') as ACCOUNT_NAME,
        try_variant_get(JSONFIELD, '$["number_of_seats"]', 'STRING') as NUMBER_OF_SEATS,
        try_variant_get(JSONFIELD, '$["subscription_end_date"]', 'STRING') as SUBSCRIPTION_END_DATE,
        try_variant_get(JSONFIELD, '$["subscription_level"]', 'STRING') as SUBSCRIPTION_LEVEL,
        try_variant_get(JSONFIELD, '$["type"]', 'STRING') as ACCOUNT_TYPE,
        try_variant_get(JSONFIELD, '$["domains"]', 'STRING') as ACCOUNT_DOMAINS,
        try_variant_get(JSONFIELD, '$["current_risk_score"]', 'STRING') as CURRENT_RISK_SCORE,
        admin_data.value:email::string as EMAIL,
        admin_data.value:first_name::string as FIRST_NAME,
        admin_data.value:id::string as ID,
        admin_data.value:last_name::string as LAST_NAME
    FROM {{ source("KNOWBE4", "REPORTING_ACCOUNT") }} Account,
        LATERAL FLATTEN (input => account.try_variant_get(JSONFIELD, '$["admins"]', 'STRING')) admin_data
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["name"]', 'STRING'),
                                    admin_data.value:first_name,
                                    admin_data.value:id,
                                    admin_data.value:last_name
                                ORDER BY _filedate DESC) = 1)
)

,transform_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        ACCOUNT_NAME,
        NUMBER_OF_SEATS,
        SUBSCRIPTION_END_DATE,
        SUBSCRIPTION_LEVEL,
        ACCOUNT_TYPE,
        ACCOUNT_DOMAINS,
        CURRENT_RISK_SCORE,
        EMAIL,
        FIRST_NAME,
        ID,
        LAST_NAME
    FROM source_data
)
,type_data as 
(
    select
        _FILENAME,
        _FILEDATE,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        ACCOUNT_NAME,
        NUMBER_OF_SEATS,
        CAST(SUBSCRIPTION_END_DATE AS DATE) AS SUBSCRIPTION_END_DATE,
        SUBSCRIPTION_LEVEL,
        ACCOUNT_TYPE,
        ACCOUNT_DOMAINS,
        CAST(CURRENT_RISK_SCORE AS NUMBER(38,3)) AS CURRENT_RISK_SCORE,
        EMAIL,
        FIRST_NAME,
        ID,
        LAST_NAME        
    from transform_data
    )
select * from type_data