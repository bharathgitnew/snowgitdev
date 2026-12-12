/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPAPI_ZCDV_T_CMTU163_TVFKT',
    	  unique_key = [''],
    	  tags=["finance", "insert_overwrite_tea_logistics"],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILENAME,
        _FILEDATE,
		try_variant_get(JSONFIELD, '$["MANDT"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["SPRAS"]', 'STRING') AS SPRAS,
		try_variant_get(JSONFIELD, '$["FKART"]', 'STRING') AS FKART,
		try_variant_get(JSONFIELD, '$["VTEXT"]', 'STRING') AS VTEXT
    from {{ source('SAPH','SAP_SDM_EV_TVFKT') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_SDM_EV_TVFKT'
        )
	and SPRAS  ='EN'
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY FKART, SPRAS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
    SELECT
        _FILENAME AS _FILENAME,
        _FILEDATE AS _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		COALESCE(SPRAS, '') as SPRAS,
		COALESCE(FKART, '') as FKART,
		COALESCE(VTEXT, '') as VTEXT
    FROM source_data 
),

type_data as (
    SELECT
        _FILENAME,
        _FILEDATE,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		SPRAS,
		FKART,
		VTEXT
    FROM transform_data 
)
	select * from type_data