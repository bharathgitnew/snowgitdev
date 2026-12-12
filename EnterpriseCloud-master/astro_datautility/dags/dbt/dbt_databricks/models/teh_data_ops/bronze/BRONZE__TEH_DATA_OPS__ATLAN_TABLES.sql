{{ config(
    alias = 'ATLAN_TABLES',
    materialized = 'tel_incremental',
    incremental_strategy = 'merge',
    unique_key = ['GUID'],
) }}

with source_data as (
    select
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
        try_variant_get(JSONFIELD, '$["guid"]', 'STRING') as GUID,
        try_variant_get(JSONFIELD, '$["display_text"]', 'STRING') as DISPLAY_TEXT,
        parse_json(try_variant_get(JSONFIELD, '$["atlan_tags"]', 'STRING')) as ATLAN_TAGS,
        parse_json(try_variant_get(JSONFIELD, '$["classification_names"]', 'STRING')) as CLASSIFICATION_NAMES,
        try_variant_get(JSONFIELD, '$["create_time"]', 'INT') as CREATE_TIME,
        try_variant_get(JSONFIELD, '$["created_by"]', 'STRING') as CREATED_BY,
        try_variant_get(JSONFIELD, '$["is_incomplete"]', 'BOOLEAN') as IS_INCOMPLETE,
        parse_json(try_variant_get(JSONFIELD, '$["labels"]', 'STRING')) as LABELS,
        parse_json(try_variant_get(JSONFIELD, '$["meaning_names"]', 'STRING')) as MEANING_NAMES,
        parse_json(try_variant_get(JSONFIELD, '$["meanings"]', 'STRING')) as MEANINGS,
        try_variant_get(JSONFIELD, '$["status"]', 'STRING') as STATUS,
        try_variant_get(JSONFIELD, '$["type_name"]', 'STRING') as TYPE_NAME,
        try_variant_get(JSONFIELD, '$["update_time"]', 'INT') as UPDATE_TIME,
        try_variant_get(JSONFIELD, '$["updated_by"]', 'STRING') as UPDATED_BY,
        parse_json(try_variant_get(JSONFIELD, '$["attributes"]', 'STRING')) as ATTRIBUTES,
    from {{ source('ATLAN', 'TABLES') }}
    qualify row_number() over(partition by GUID order by UPDATE_TIME desc, _FILEDATE desc) = 1
),

transform_data as (
    select 
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH, -- Adds column to table on full refresh.
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
        GUID,
        DISPLAY_TEXT,
        ATLAN_TAGS,
        CLASSIFICATION_NAMES,
        CREATE_TIME,
        CREATED_BY,
        IS_INCOMPLETE,
        LABELS,
        MEANING_NAMES,
        MEANINGS,
        STATUS,
        TYPE_NAME,
        UPDATE_TIME,
        UPDATED_BY,
        ATTRIBUTES,
    from source_data
),

type_data as (
    select 
        _AUDIT_LOG_ID,
        _ROW_HASH,
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
        GUID,
        DISPLAY_TEXT,
        ATLAN_TAGS,
        CLASSIFICATION_NAMES,
        CREATE_TIME,
        CREATED_BY,
        IS_INCOMPLETE,
        LABELS,
        MEANING_NAMES,
        MEANINGS,
        STATUS,
        TYPE_NAME,
        UPDATE_TIME,
        UPDATED_BY,
        ATTRIBUTES,
    from transform_data
)

select * from type_data
