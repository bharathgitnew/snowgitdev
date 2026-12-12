{{ config(
    alias='NOW_NCDR_PARTS_HISTORY',
    materialized='tel_incremental',
    incremental_strategy = 'merge',
    unique_key = ['NCDR_PART_AUDIT_ID'],
) }}

with source_data as (
    select
        _FILEDATE,
        _FILENAME,
        try_variant_get(JSONFIELD, '$["NCDR_PART_AUDIT_ID"]', 'STRING') as NCDR_PART_AUDIT_ID,
        try_variant_get(JSONFIELD, '$["NCDR_PART_ID"]', 'STRING') as NCDR_PART_ID,
        try_variant_get(JSONFIELD, '$["NCDR_NUMBER"]', 'STRING') as NCDR_NUMBER,
        try_variant_get(JSONFIELD, '$["PART_NUMBER"]', 'STRING') as PART_NUMBER,
        try_variant_get(JSONFIELD, '$["QUANTITY"]', 'STRING') as QUANTITY,
        try_variant_get(JSONFIELD, '$["UNIT_OF_MEASURE"]', 'STRING') as UNIT_OF_MEASURE,
        try_variant_get(JSONFIELD, '$["READY_BY_FACTORY"]', 'STRING') as READY_BY_FACTORY,
        try_variant_get(JSONFIELD, '$["URL_REFERENCE"]', 'STRING') as URL_REFERENCE,
        try_variant_get(JSONFIELD, '$["DESCRIPTION"]', 'STRING') as DESCRIPTION,
        try_variant_get(JSONFIELD, '$["CREATE_DATE"]', 'STRING') as CREATE_DATE,
        try_variant_get(JSONFIELD, '$["NCDR_PART_AUDIT_EVENT_ID"]', 'STRING') as NCDR_PART_AUDIT_EVENT_ID,
        try_variant_get(JSONFIELD, '$["EVENT_DESCRIPTION"]', 'STRING') as EVENT_DESCRIPTION,
        try_variant_get(JSONFIELD, '$["EMPLOYEE_NUMBER"]', 'STRING') as EMPLOYEE_NUMBER,
        try_variant_get(JSONFIELD, '$["EMPLOYEE_NAME"]', 'STRING') as EMPLOYEE_NAME,
    from {{ source('NOW', 'NCDR_PARTS_HISTORY') }}
    where _FILEDATE > (select ifnull(max(_FILEDATE), '1900-01-01') from {{ this }})
    qualify row_number() over(partition by NCDR_PART_AUDIT_ID order by CREATE_DATE desc, _FILEDATE desc, _UPLOADDATE desc) = 1
),

transform_data as (
    select 
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        *
    from source_data
),

type_data as (
    select 
        _AUDIT_LOG_ID,
        _ROW_HASH,
        _FILEDATE,
        _FILENAME,
        NCDR_PART_AUDIT_ID,
        NCDR_PART_ID,
        NCDR_NUMBER,
        PART_NUMBER,
        QUANTITY,
        UNIT_OF_MEASURE,
        READY_BY_FACTORY,
        URL_REFERENCE,
        DESCRIPTION,
        CREATE_DATE::timestamp::string AS CREATE_DATE,
        NCDR_PART_AUDIT_EVENT_ID,
        EVENT_DESCRIPTION,
        EMPLOYEE_NUMBER,
        EMPLOYEE_NAME,
    from transform_data
)

select * from type_data

