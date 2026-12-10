
{{ config(
    alias = 'SAP_US_PMT_EV_AFIH',
    materialized = 'incremental',
    incremental_strategy = 'merge',
    unique_key = ['AUFNR'],
    enabled = false,
) }}

with source_data as (
    select
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') as DELFLAG,
        try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS CDCHANGENR,
        try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') as PSL_INSDATE,
        try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') as PSL_UPDDATE,
        try_variant_get(JSONFIELD, '$["AUFNR"]', 'STRING') as AUFNR,
        try_variant_get(JSONFIELD, '$["ARTPR"]', 'STRING') as ARTPR,
        try_variant_get(JSONFIELD, '$["ILOAN"]', 'STRING') as ILOAN,
        try_variant_get(JSONFIELD, '$["ILOAI"]', 'STRING') as ILOAI,
        try_variant_get(JSONFIELD, '$["IWERK"]', 'STRING') as IWERK,
        try_variant_get(JSONFIELD, '$["PM_OBJTY"]', 'STRING') as PM_OBJTY,
        try_variant_get(JSONFIELD, '$["GEWRK"]', 'STRING') as GEWRK,
        try_variant_get(JSONFIELD, '$["KUNUM"]', 'STRING') as KUNUM,
        try_variant_get(JSONFIELD, '$["OBKNR"]', 'STRING') as OBKNR,
        try_variant_get(JSONFIELD, '$["ADDAT"]', 'STRING') as ADDAT,
        try_variant_get(JSONFIELD, '$["ADUHR"]', 'STRING') as ADUHR,
        try_variant_get(JSONFIELD, '$["IPHAS"]', 'STRING') as IPHAS,
        try_variant_get(JSONFIELD, '$["ILART"]', 'STRING') as ILART,
        try_variant_get(JSONFIELD, '$["AKKNZ"]', 'STRING') as AKKNZ,
        try_variant_get(JSONFIELD, '$["DEVICEID"]', 'STRING') as DEVICEID,
        try_variant_get(JSONFIELD, '$["SCREENTY"]', 'STRING') as SCREENTY,
    from {{ source('SAPH', 'SAP_US_PMT_EV_AFIH') }} 
    {% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY AUFNR ORDER BY _FILEDATE DESC )) = 1
),

transform_data as (
    select 
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') AS _ROW_HASH, -- Adds column to table on full refresh.
        DELFLAG,
        CDCHANGENR,
        PSL_INSDATE,
        PSL_UPDDATE,
        AUFNR,
        ARTPR,
        ILOAN,
        ILOAI,
        IWERK,
        PM_OBJTY,
        GEWRK,
        KUNUM,
        OBKNR,
        ADDAT,
        ADUHR,
        IPHAS,
        ILART,
        AKKNZ,
        DEVICEID,
        SCREENTY,
    from source_data
),

type_data as (
    select 
        _FILENAME,
        _FILEDATE,
        _AUDIT_LOG_ID,
        _ROW_HASH,
        DELFLAG,
        CDCHANGENR,
        PSL_INSDATE,
        PSL_UPDDATE,
        AUFNR,
        ARTPR,
        ILOAN,
        ILOAI,
        IWERK,
        PM_OBJTY,
        GEWRK,
        KUNUM,
        OBKNR,
        ADDAT,
        ADUHR,
        IPHAS,
        ILART,
        AKKNZ,
        DEVICEID,
        SCREENTY,
    from transform_data
)

select * from type_data
