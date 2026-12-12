{{ config(
    alias = 'SHAREPOINT_TMEA_MACHINE_EXPORT_PRICING',
    materialized = 'tel_incremental',
    incremental_strategy = 'merge',
) }}

with source_data as (
    select
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
        try_variant_get(JSONFIELD, '$["DELIVERY_NUMBER"]', 'STRING') as DELIVERY_NUMBER,
        try_variant_get(JSONFIELD, '$["DELIVERY_ITEM"]', 'STRING') as DELIVERY_ITEM,
        try_variant_get(JSONFIELD, '$["PRICE_EACH"]', 'STRING') as PRICE_EACH,
    from {{ source('SHAREPOINT', 'TMEA_MACHINE_EXPORT_PRICING') }} 
),

transform_data as (
    select 
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH, -- Adds column to table on full refresh.
        *
    from source_data
),

type_data as (
    select 
        _AUDIT_LOG_ID,
        _ROW_HASH,
        _FILENAME,
        _FILEDATE,
        _UPLOADDATE,
        DELIVERY_NUMBER,
        DELIVERY_ITEM,
        PRICE_EACH,
    from transform_data
)

select * from type_data
