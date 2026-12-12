/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
    	  alias='SAPAPI_ZCDV_T_CMTU177_TVV1T',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILENAME,
        _FILEDATE,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["Spras"]', 'STRING') AS SPRAS,
		try_variant_get(JSONFIELD, '$["Kvgr1"]', 'STRING') AS KVGR1,
		try_variant_get(JSONFIELD, '$["Bezei"]', 'STRING') AS BEZEI
    FROM {{ source('SAPAPI','ZCDV_T_CMTU177_TVV1T') }}
    where _FILEDATE = (select ifnull(try_to_timestamp_ntz(max(MAX_FILE_DATE), 'YYYY-MM-DD_hh_mi_ss_ff6'), '1970-01-01') from {{ source('SAPAPI', 'CONTROLTABLE') }} where TABLE_NAME = 'ZCDV_T_CMTU177')

	),
	
	transform_data as (
    SELECT
        _FILENAME AS _FILENAME,
        _FILEDATE AS _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		SPRAS as SPRAS,
		KVGR1 as KVGR1,
		BEZEI as BEZEI
    FROM source_data 
),
type_data as (
    SELECT
        _FILENAME,
        _FILEDATE,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		SPRAS,
		KVGR1,
		BEZEI
    FROM transform_data 
)

	select * from type_data