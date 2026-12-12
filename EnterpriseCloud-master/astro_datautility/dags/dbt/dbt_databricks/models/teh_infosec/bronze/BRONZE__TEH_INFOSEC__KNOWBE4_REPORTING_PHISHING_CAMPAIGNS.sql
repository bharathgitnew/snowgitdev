{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='KNOWBE4_REPORTING_PHISHING_CAMPAIGNS'
) }}

with source_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["campaign_id"]', 'STRING') as CAMPAIGN_ID,
        try_variant_get(JSONFIELD, '$["create_date"]', 'STRING') as CREATE_DATE,
        try_variant_get(JSONFIELD, '$["difficulty_filter"]', 'STRING') as DIFFICULTY_FILTER,
        try_variant_get(JSONFIELD, '$["frequency"]', 'STRING') as FREQUENCY,
        groups_data.value:group_id::string as GROUP_ID,
        groups_data.value:name::string as GROUP_NAME,        
        try_variant_get(JSONFIELD, '$["hidden"]', 'STRING') as HIDDEN,
        try_variant_get(JSONFIELD, '$["last_phish_prone_percentage"]', 'STRING') as LAST_PHISH_PRONE_PERCENTAGE,
        try_variant_get(JSONFIELD, '$["last_run"]', 'STRING') as LAST_RUN,
        try_variant_get(JSONFIELD, '$["name"]', 'STRING') as NAME,
        psts_data.value:phish_prone_percentage::string as PST_PHISH_PRONE_PERCENTAGE,
        psts_data.value:pst_id::string as PST_ID,
        psts_data.value:start_date::string as PST_START_DATE,
        psts_data.value:status::string as PST_STATUS,
        psts_data.value:users_count::string as PST_USER_COUNT,
        try_variant_get(JSONFIELD, '$["psts_count"]', 'STRING') as PSTS_COUNT,
        try_variant_get(JSONFIELD, '$["send_duration"]', 'STRING') as SEND_DURATION,
        try_variant_get(JSONFIELD, '$["status"]', 'STRING') as STATUS,      
        try_variant_get(JSONFIELD, '$["track_duration"]', 'STRING') as TRACK_DURATION 
    FROM {{ source("KNOWBE4", "REPORTING_PHISHING_CAMPAIGNS") }} Campaigns,
        LATERAL FLATTEN (input => Campaigns.try_variant_get(JSONFIELD, '$["groups"]', 'STRING')) groups_data,
        LATERAL FLATTEN (input => Campaigns.try_variant_get(JSONFIELD, '$["psts"]', 'STRING')) psts_data
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["campaign_id"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["create_date"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["campaign_id"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["name"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["phish_prone_percentage"]', 'STRING'),
                                    groups_data.value:group_id,
                                    groups_data.value:name,
                                    try_variant_get(JSONFIELD, '$["last_run"]', 'STRING'),
                                    psts_data.value:PST_ID,
                                    psts_data.value:phish_prone_percentage
                                ORDER BY _filedate DESC) = 1)
)

,transform_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        CAMPAIGN_ID,
        NAME,
        CREATE_DATE,
        DIFFICULTY_FILTER,
        FREQUENCY,
        HIDDEN,
        GROUP_ID,
        GROUP_NAME,
        LAST_RUN,
        LAST_PHISH_PRONE_PERCENTAGE,
        STATUS,
        SEND_DURATION,
        TRACK_DURATION,
        PST_ID,
        PST_START_DATE,
        PST_STATUS,
        PST_PHISH_PRONE_PERCENTAGE,
        PSTS_COUNT
    FROM source_data
)
,type_data as 
(
    select
        _FILENAME,
        _FILEDATE,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        CAMPAIGN_ID,
        NAME,
        CREATE_DATE,
        DIFFICULTY_FILTER,
        FREQUENCY,
        HIDDEN,
        GROUP_ID,
        GROUP_NAME,
        LAST_RUN,
        LAST_PHISH_PRONE_PERCENTAGE,
        STATUS,
        SEND_DURATION,
        TRACK_DURATION,
        PST_ID,
        PST_START_DATE,
        PST_STATUS,
        PST_PHISH_PRONE_PERCENTAGE,
        PSTS_COUNT    
    from transform_data
    )
select * from type_data