/************
Model file generated from SAPAPIUtility
*************/


{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
    alias='SAPAPI_ZCDV_T_CMTU032_A901',
    unique_key = ['']
) }}

with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["KAPPL"]', 'STRING') AS KAPPL,
		try_variant_get(JSONFIELD, '$["KSCHL"]', 'STRING') AS KSCHL,
		try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING') AS VKORG,
		try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING') AS KUNNR,
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS MATNR,
		try_variant_get(JSONFIELD, '$["DATBI"]', 'STRING') AS DATBI,
		try_variant_get(JSONFIELD, '$["DATAB"]', 'STRING') AS DATAB,
		try_variant_get(JSONFIELD, '$["KNUMH"]', 'STRING') AS KNUMH,
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE,
    from {{ source('SAPH','SAP_SDM_EV_A901_GMX') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_SDM_EV_A901_GMX'
        )
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY DATBI, KAPPL, KSCHL, KUNNR, MATNR, VKORG ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),

transform_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        MANDT as MANDT,
        KAPPL as KAPPL,
        KSCHL as KSCHL,
        VKORG as VKORG,
        KUNNR as KUNNR,
        MATNR as MATNR,
        lead(COALESCE(REGEXP_REPLACE(try_to_date(`DATAB`),'-',''),'')) over (partition by KAPPL,KSCHL,VKORG,KUNNR,MATNR order by DATAB) as NEXT_DATAB,
        date_format(dateadd('day', -1, try_to_date(NEXT_DATAB, 'yyyyMMdd')), 'yyyyMMdd') as ADJ_DATBI,
        coalesce(ADJ_DATBI, REGEXP_REPLACE(try_to_date(`DATBI`),'-',''), 0) as DATBI,
        COALESCE(REGEXP_REPLACE(try_to_date(`DATAB`),'-',''),'') as DATAB,
        COALESCE(LPAD(`KNUMH`,'10','0'),'') AS KNUMH,
        UPDATE_DATE as UPDATE_DATE
FROM source_data 
),

type_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        MANDT,
        KAPPL,
        KSCHL,
        VKORG,
        KUNNR,
        MATNR,
        DATBI,
        DATAB,
        KNUMH,
        UPDATE_DATE
FROM transform_data 
)

	select * from type_data