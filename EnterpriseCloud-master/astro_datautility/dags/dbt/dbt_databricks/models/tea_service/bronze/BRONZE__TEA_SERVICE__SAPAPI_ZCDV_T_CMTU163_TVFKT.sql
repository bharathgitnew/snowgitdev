/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPAPI_ZCDV_T_CMTU163_TVFKT',
    	  unique_key = [''],
    	  tags=["finance"],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["Spras"]', 'STRING') AS SPRAS,
		try_variant_get(JSONFIELD, '$["Fkart"]', 'STRING') AS FKART,
		try_variant_get(JSONFIELD, '$["Vtext"]', 'STRING') AS VTEXT
    FROM {{ source('SAPAPI','ZCDV_T_CMTU163_TVFKT') }}
    where _FILEDATE = (select ifnull(try_to_timestamp_ntz(max(MAX_FILE_DATE), 'YYYY-MM-DD_hh_mi_ss_ff6'), '1970-01-01') from {{ source('SAPAPI', 'CONTROLTABLE') }} where TABLE_NAME = 'ZCDV_T_CMTU163')

	),
	
	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		SPRAS as SPRAS,
		FKART as FKART,
		VTEXT as VTEXT
    FROM source_data 
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        AUDIT_LOG_ID,
        _ROW_HASH,
		SPRAS,
		FKART,
		VTEXT
    FROM transform_data 
)

	select * from type_data