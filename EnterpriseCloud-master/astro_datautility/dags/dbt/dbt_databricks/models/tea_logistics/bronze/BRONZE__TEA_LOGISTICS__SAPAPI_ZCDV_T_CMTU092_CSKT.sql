/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
    	  alias='SAPAPI_ZCDV_T_CMTU092_CSKT',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILENAME,
        _FILEDATE,
		try_variant_get(JSONFIELD, '$["MANDT"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["SPRAS"]', 'STRING') AS SPRAS,
		try_variant_get(JSONFIELD, '$["KOKRS"]', 'STRING') AS KOKRS,
		try_variant_get(JSONFIELD, '$["KOSTL"]', 'STRING') AS KOSTL,
		try_variant_get(JSONFIELD, '$["DATBI"]', 'STRING') AS DATBI,
		try_variant_get(JSONFIELD, '$["KTEXT"]', 'STRING') AS KTEXT,
		try_variant_get(JSONFIELD, '$["LTEXT"]', 'STRING') AS LTEXT,
		try_variant_get(JSONFIELD, '$["MCTXT"]', 'STRING') AS MCTXT,
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE
    	FROM {{ source('SAPH','SAP_COM_EV_CSKT') }}
		WHERE _FILEDATE::STRING = (
			SELECT MAX(RUN_TIME)::STRING
			FROM {{ source('SAPH', 'CONTROLTABLE') }}
			WHERE TABLE_NAME = 'SAP_COM_EV_CSKT'
        )
		QUALIFY ROW_NUMBER() OVER ( PARTITION BY DATBI, KOKRS, KOSTL, SPRAS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
		),
	
	transform_data as (
    SELECT
        _FILENAME AS _FILENAME,
        _FILEDATE AS _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		SPRAS as SPRAS,
		KOKRS as KOKRS,
		KOSTL as KOSTL,
		COALESCE(REGEXP_REPLACE(try_to_date(`DATBI`),'-',''),'') as `DATBI`,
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
		KOKRS,
		KOSTL,
		DATBI,
		KTEXT,
		LTEXT,
		MCTXT,
		UPDATE_DATE
    FROM transform_data 
)

	select * from type_data