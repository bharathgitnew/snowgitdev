/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPAPI_ZCDV_T_CMTU129_T161T',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT DISTINCT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["MANDT"]', 'STRING') AS MANDT, --this value is always null even in SAPAPI.
		try_variant_get(JSONFIELD, '$["SPRAS"]', 'STRING') AS SPRAS,
		try_variant_get(JSONFIELD, '$["BSART"]', 'STRING') AS BSART,
		try_variant_get(JSONFIELD, '$["BSTYP"]', 'STRING') AS BSTYP,
		try_variant_get(JSONFIELD, '$["BATXT"]', 'STRING') AS BATXT
    FROM {{ source('SAPH','SAP_MMM_EV_T161T') }}
    	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_MMM_EV_T161T'
        )
	and SPRAS ='EN'
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY BSART, BSTYP, SPRAS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		MANDT as MANDT,
		SPRAS as SPRAS,
		BSART as BSART,
		BSTYP as BSTYP,
		BATXT as BATXT
    FROM source_data 
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		MANDT,
		SPRAS,
		BSART,
		BSTYP,
		BATXT
    FROM transform_data 
)

	select * from type_data