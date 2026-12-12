{{ config(
        alias='SHAREPOINT_SERVICE_BUSINESS_UNIT_MAPPING',
        materialized='tel_incremental',
        incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
        transient = false
) }}

with source_data as (
    select
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Title::STRING AS BU_SOURCE_KEY,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_1::STRING as LEGACY_BU,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_2::STRING as BU_GROUP,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_3::STRING as BU_GROUP_LEADER,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_4::STRING as BU_GROUP_LEADER_ID,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_5::STRING as SERVICE_SEGMENT_CODE_ORACLE,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_6::STRING as SERVICE_COST_CENTER,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_7::STRING as BU_GROUP2
    from {{ source('SHAREPOINT', 'SERVICE_BUSINESS_UNIT_MAPPING') }}
    where _FILEDATE = (select max(_FILEDATE) from {{ source('SHAREPOINT', 'SERVICE_BUSINESS_UNIT_MAPPING') }})
),

transform_data as (
    select
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        _UPLOADDATE,
        BU_SOURCE_KEY,
        LEGACY_BU,
        BU_GROUP,
        BU_GROUP_LEADER,
        BU_GROUP_LEADER_ID,
        SERVICE_SEGMENT_CODE_ORACLE,
        SERVICE_COST_CENTER,
        BU_GROUP2
from source_data
),

type_data as (
    select
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        _UPLOADDATE,
        BU_SOURCE_KEY,
        LEGACY_BU,
        BU_GROUP,
        BU_GROUP_LEADER,
        BU_GROUP_LEADER_ID,
        SERVICE_SEGMENT_CODE_ORACLE,
        SERVICE_COST_CENTER,
        BU_GROUP2
from transform_data
)

select * from type_data