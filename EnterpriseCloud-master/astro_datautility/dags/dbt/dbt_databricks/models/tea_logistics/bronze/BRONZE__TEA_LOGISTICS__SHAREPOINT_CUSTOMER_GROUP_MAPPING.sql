{{ config(
        alias='SHAREPOINT_CUSTOMER_GROUP_MAPPING',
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
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Title::String as ACCOUNT_NUMBER,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_1::String as CUSTOMER_GROUP,
        try_variant_get(JSONFIELD, '$["fields"]', 'STRING').field_2::String as CUSTOMER_GROUP2
    from {{ source('SHAREPOINT', 'CUSTOMER_GROUP_MAPPING') }}
    where _FILEDATE = (select max(_FILEDATE) from {{ source('SHAREPOINT', 'CUSTOMER_GROUP_MAPPING') }})
),

transform_data as (
    select
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        _UPLOADDATE,
        ACCOUNT_NUMBER,
        CUSTOMER_GROUP,
        CUSTOMER_GROUP2
from source_data
),

type_data as (
    select
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        _UPLOADDATE,
        ACCOUNT_NUMBER,
        CUSTOMER_GROUP,
        CUSTOMER_GROUP2
from transform_data
)

select * from type_data