/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
    	  alias='SAPAPI_ZCDV_T_CMTU091_CEPCT',
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILENAME,
        _FILEDATE,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["SPRAS"]', 'STRING') AS SPRAS,
		try_variant_get(JSONFIELD, '$["PRCTR"]', 'STRING') AS PRCTR,
		try_variant_get(JSONFIELD, '$["DATBI"]', 'STRING') AS DATBI,
		try_variant_get(JSONFIELD, '$["KOKRS"]', 'STRING') AS KOKRS,
		try_variant_get(JSONFIELD, '$["KTEXT"]', 'STRING') AS KTEXT,
		try_variant_get(JSONFIELD, '$["LTEXT"]', 'STRING') AS LTEXT,
		try_variant_get(JSONFIELD, '$["Mctxt"]', 'STRING') AS MCTXT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE -- No Mapping in GMX
    FROM {{ source('SAPH','SAP_COM_EV_CEPCT') }}
		WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_COM_EV_CEPCT'
        )
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY DATBI, KOKRS, PRCTR, SPRAS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
    SELECT
        _FILENAME AS _FILENAME,
        _FILEDATE AS _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		SPRAS as SPRAS,
		PRCTR as PRCTR,
		TO_CHAR(TO_DATE(DATBI), 'yyyyMMdd') AS DATBI,
		KOKRS as KOKRS,
		KTEXT as KTEXT,
		LTEXT as LTEXT,
		MCTXT as MCTXT,
		UPDATE_DATE as UPDATE_DATE
    FROM source_data 
),

type_data as (
    SELECT
        _FILENAME,
        _FILEDATE,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		SPRAS,
		PRCTR,
		DATBI,
		KOKRS,
		KTEXT,
		LTEXT,
		MCTXT,
		UPDATE_DATE
    FROM transform_data 
)

	select * from type_data