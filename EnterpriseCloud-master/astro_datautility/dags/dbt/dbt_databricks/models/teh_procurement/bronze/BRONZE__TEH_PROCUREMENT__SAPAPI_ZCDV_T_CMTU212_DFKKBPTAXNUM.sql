/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPAPI_ZCDV_T_CMTU212_DFKKBPTAXNUM',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["MANDT"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["CLIENT"]', 'STRING') AS CLIENT,
		try_variant_get(JSONFIELD, '$["PARTNER"]', 'STRING') AS PARTNER,
		try_variant_get(JSONFIELD, '$["TAXTYPE"]', 'STRING') AS TAXTYPE,
		try_variant_get(JSONFIELD, '$["TAXNUM"]', 'STRING') AS TAXNUM,
		try_variant_get(JSONFIELD, '$["TAXNUMXL"]', 'STRING') AS TAXNUMXL
    FROM {{ source('SAPH','SAP_FIM_EV_DFKKBPTAXNUM_GMX') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_FIM_EV_DFKKBPTAXNUM_GMX'

        )

	QUALIFY ROW_NUMBER() OVER ( PARTITION BY CLIENT, PARTNER, TAXTYPE ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		CLIENT as CLIENT,
		PARTNER as PARTNER,
		TAXTYPE as TAXTYPE,
		coalesce(`TAXNUM`,'', 0) as `TAXNUM`,
		coalesce(`TAXNUMXL`,'', 0) as `TAXNUMXL`
    FROM source_data 
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		CLIENT,
		PARTNER,
		TAXTYPE,
		TAXNUM,
		TAXNUMXL
    FROM transform_data 
)

	select * from type_data