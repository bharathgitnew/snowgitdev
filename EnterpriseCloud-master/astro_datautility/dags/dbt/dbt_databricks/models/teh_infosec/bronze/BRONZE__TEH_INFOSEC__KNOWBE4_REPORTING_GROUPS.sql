{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='KNOWBE4_REPORTING_GROUPS'
) }}

with source_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["current_risk_score"]', 'STRING') as CURRENT_RISK_SCORE,
        try_variant_get(JSONFIELD, '$["group_type"]', 'STRING') as GROUP_TYPE,
        try_variant_get(JSONFIELD, '$["id"]', 'STRING') as ID,
        try_variant_get(JSONFIELD, '$["member_count"]', 'STRING') as MEMBER_COUNT,
        try_variant_get(JSONFIELD, '$["name"]', 'STRING') as NAME,
        try_variant_get(JSONFIELD, '$["status"]', 'STRING') as STATUS
    FROM {{ source("KNOWBE4", "REPORTING_GROUPS") }}
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["id"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["group_type"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["NAME"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["STATUS"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["member_count"]', 'STRING'),
                                    try_variant_get(JSONFIELD, '$["current_risk_score"]', 'STRING')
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
        NAME,
        STATUS,
        GROUP_TYPE,
        CURRENT_RISK_SCORE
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
        NAME,
        STATUS,
        GROUP_TYPE,
        CURRENT_RISK_SCORE
    from transform_data
    )
select * from type_data