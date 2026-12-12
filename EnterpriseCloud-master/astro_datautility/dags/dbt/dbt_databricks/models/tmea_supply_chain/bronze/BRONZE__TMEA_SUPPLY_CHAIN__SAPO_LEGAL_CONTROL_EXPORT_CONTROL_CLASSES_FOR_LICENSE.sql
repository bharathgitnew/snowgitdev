{{ config(
        materialized='tel_incremental',
        incremental_strategy='merge',
        alias='SAPO_LEGAL_CONTROL_EXPORT_CONTROL_CLASSES_FOR_LICENSE',
        unique_key = ['MANDT','GEGRU','GEART','ALNUM','GENNR','SECGK'],
        transient=false
) }}

with source_data as (
    select
		_CAPTUREDATETIME,
        MANDT AS MANDT,
        GEGRU AS GEGRU,
        GEART AS GEART,
        ALNUM AS ALNUM,
        GENNR AS GENNR,
        SECGK AS SECGK
    from {{source('SAP_ORACLE_LIVE', 'T606Y')}}
),

transform_is_deleted as (
    select
		tgt._CAPTUREDATETIME,
		tgt._AUDIT_LOG_ID,
		tgt._ROW_HASH,
        tgt.MANDT,
        tgt.GEGRU,
        tgt.GEART,
        tgt.ALNUM,
        tgt.GENNR,
        tgt.SECGK
    from {{ this }} tgt
    left join source_data src
        on tgt.MANDT=src.MANDT
        and tgt.GEGRU=src.GEGRU
        and tgt.GEART=src.GEART
        and tgt.ALNUM=src.ALNUM
        and tgt.GENNR=src.GENNR
        and tgt.SECGK=tgt.SECGK
	where src.MANDT is null
        and src.GEGRU is null
        and src.GEART is null
        and src.ALNUM is null
        and src.GENNR is null
        and src.SECGK is null
),

transform_data as (
    select
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) as _ROW_HASH,
		_CAPTUREDATETIME,
        MANDT,
        GEGRU,
        GEART,
        ALNUM,
        GENNR,
        SECGK,
		'No' as IS_DELETED
    from source_data
    
    union
    
    select
		_AUDIT_LOG_ID,
		_ROW_HASH,
		_CAPTUREDATETIME,
        MANDT,
        GEGRU,
        GEART,
        ALNUM,
        GENNR,
        SECGK,
		'Yes' as IS_DELETED
    from transform_is_deleted
),

type_data as (
    select
		cast(_AUDIT_LOG_ID as VARCHAR(128)) as _AUDIT_LOG_ID,
		cast(_ROW_HASH as VARCHAR(128)) as _ROW_HASH,
		cast(_CAPTUREDATETIME as TIMESTAMP_LTZ(9)) as _CAPTUREDATETIME,
        MANDT,
        GEGRU,
        GEART,
        ALNUM,
        GENNR,
        SECGK,
		IS_DELETED
    from transform_data
)
select * from type_data