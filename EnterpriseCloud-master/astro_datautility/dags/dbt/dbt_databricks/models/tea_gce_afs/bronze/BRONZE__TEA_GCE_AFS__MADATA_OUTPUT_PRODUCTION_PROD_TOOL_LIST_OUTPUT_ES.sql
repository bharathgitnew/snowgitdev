/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_OUTPUT_PRODUCTION_PROD_TOOL_LIST_OUTPUT_ES',
	transient=false,
	tags=["MADATA_OUTPUT_PRODUCTION"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Process Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["Type"]', 'STRING') AS TYPE,
		try_variant_get(JSONFIELD, '$["Cu/Non-Cu"]', 'STRING') AS CU_NON_CU,
		try_variant_get(JSONFIELD, '$["Fab"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["Include"]', 'BOOLEAN') AS INCLUDE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["ENTITY_Count"]', 'DOUBLE') AS ENTITY_COUNT
	FROM {{ source("ADS", "PROD_TOOL_LIST_OUTPUT_ES") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('ADS', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'Prod_Tool_List_Output_ES' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		ENTITY,
		CEID,
		PROCESS_NODE,
		LOCATION,
		TYPE,
		CU_NON_CU,
		FAB,
		INCLUDE,
		WW,
		ENTITY_COUNT
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(ID AS NUMBER(38,10)) AS ID,
		ENTITY,
		CEID,
		PROCESS_NODE,
		LOCATION,
		TYPE,
		CU_NON_CU,
		FAB,
		CAST(INCLUDE AS BOOLEAN) AS INCLUDE,
		WW,
		CAST(ENTITY_COUNT AS DOUBLE) AS ENTITY_COUNT
	FROM transform_data
)

SELECT * FROM type_data