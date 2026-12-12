/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
    	  alias='SAPAPI_ZCDV_T_CMTU241_A017',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["KAPPL"]', 'STRING') AS KAPPL,
		try_variant_get(JSONFIELD, '$["KSCHL"]', 'STRING') AS KSCHL,
		try_variant_get(JSONFIELD, '$["LIFNR"]', 'STRING') AS LIFNR,
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS MATNR,
		try_variant_get(JSONFIELD, '$["EKORG"]', 'STRING') AS EKORG,
		try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS WERKS,
		try_variant_get(JSONFIELD, '$["ESOKZ"]', 'STRING') AS ESOKZ,
		try_variant_get(JSONFIELD, '$["DATBI"]', 'STRING') AS DATBI,
		try_variant_get(JSONFIELD, '$["DATAB"]', 'STRING') AS DATAB,
		try_variant_get(JSONFIELD, '$["KNUMH"]', 'STRING') AS KNUMH
    FROM {{ source('SAPH','SAP_MMM_EV_A017') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_MMM_EV_A017'
        )
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY DATBI, EKORG, ESOKZ, KAPPL, KSCHL, LIFNR, MATNR, WERKS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        KAPPL as KAPPL,
        KSCHL as KSCHL,
        LIFNR as LIFNR,
        MATNR as MATNR,
        EKORG as EKORG,
        WERKS as WERKS,
        ESOKZ as ESOKZ,
        REGEXP_REPLACE(try_to_date(`DATBI`),'-','') AS `DATBI`,--Changes as a part of GMX migration
        REGEXP_REPLACE(try_to_date(`DATAB`),'-','') AS `DATAB`,--Changes as a part of GMX migration
        LPAD(`KNUMH`,10,'0') AS `KNUMH`,--Changes as a part of GMX migration
FROM source_data 
),

type_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        KAPPL,
        KSCHL,
        LIFNR,
        MATNR,
        EKORG,
        WERKS,
        ESOKZ,
        DATBI,
        DATAB,
        KNUMH
FROM transform_data 
)

	select * from type_data