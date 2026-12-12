/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPAPI_ZCDV_T_CMTU249_T015WT',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["SPRAS"]', 'STRING') AS SPRAS,
		try_variant_get(JSONFIELD, '$["BANKS"]', 'STRING') AS BANKS,
		try_variant_get(JSONFIELD, '$["ZLSCH"]', 'STRING') AS ZLSCH,
		try_variant_get(JSONFIELD, '$["DTAWS"]', 'STRING') AS DTAWS,
		try_variant_get(JSONFIELD, '$["TEXT"]', 'STRING') AS TEXT
    FROM {{ source('SAPAPI','ZCDV_T_CMTU249_T015WT') }}
    where _FILEDATE = (select ifnull(try_to_timestamp_ntz(max(MAX_FILE_DATE), 'YYYY-MM-DD_hh_mi_ss_ff6'), '1970-01-01') from {{ source('SAPAPI', 'CONTROLTABLE') }} where TABLE_NAME = 'ZCDV_T_CMTU249')

	),
	
	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		SPRAS as SPRAS,
		BANKS as BANKS,
		ZLSCH as ZLSCH,
		DTAWS as DTAWS,
		TEXT as TEXT
    FROM source_data 
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		SPRAS,
		BANKS,
		ZLSCH,
		DTAWS,
		TEXT
    FROM transform_data 
)

	select * from type_data