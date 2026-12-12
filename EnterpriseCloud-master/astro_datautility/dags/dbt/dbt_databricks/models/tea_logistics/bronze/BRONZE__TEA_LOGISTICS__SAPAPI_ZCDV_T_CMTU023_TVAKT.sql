/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPAPI_ZCDV_T_CMTU023_TVAKT',
    	  tags=["finance", "insert_overwrite_tea_logistics"],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILENAME,
        _FILEDATE,
		try_variant_get(JSONFIELD, '$["MANDT"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["SPRAS"]', 'STRING') AS SPRAS,
		try_variant_get(JSONFIELD, '$["AUART"]', 'STRING') AS AUART,
		try_variant_get(JSONFIELD, '$["BEZEI"]', 'STRING') AS BEZEI
    from {{ source('SAPH','SAP_SDM_EV_TVAKT') }}
    WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_SDM_EV_TVAKT'
        )
	and SPRAS ='EN'
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY AUART, SPRAS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
    SELECT
        _FILENAME AS _FILENAME,
        _FILEDATE AS _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		MANDT as MANDT,
		SPRAS as SPRAS,
		AUART as AUART,
		BEZEI as BEZEI
    FROM source_data 
),

type_data as (
    SELECT
        _FILENAME,
        _FILEDATE,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		MANDT,
		SPRAS,
		AUART,
		BEZEI
    FROM transform_data 
)

	select * from type_data 