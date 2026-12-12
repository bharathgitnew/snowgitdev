/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='PARTS_COUNTER_PRODUCTION_PROD_ENTITY_RESET',
	transient=false,
	tags=["PARTS_COUNTER_PRODUCTION"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["Entity_Reset_Id"]', 'NUMBER(38,10)') AS ENTITY_RESET_ID,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Process_Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["Ch_Type"]', 'STRING') AS CH_TYPE,
		try_variant_get(JSONFIELD, '$["Part"]', 'STRING') AS PART,
		try_variant_get(JSONFIELD, '$["Reset_Count"]', 'NUMBER(38,10)') AS RESET_COUNT,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Reset_Date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS RESET_DATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["FAB_ENTITY"]', 'STRING') AS FAB_ENTITY
	FROM {{ source("ADS", "PROD_ENTITY_RESET") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('ADS', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'Prod_Entity_Reset' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ENTITY_RESET_ID,
		ENTITY,
		CEID,
		PROCESS_NODE,
		CH_TYPE,
		PART,
		RESET_COUNT,
		RESET_DATE,
		WW,
		FAB_ENTITY
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(ENTITY_RESET_ID AS NUMBER(38,10)) AS ENTITY_RESET_ID,
		ENTITY,
		CAST(CEID AS VARCHAR) AS CEID,
		PROCESS_NODE,
		CAST(CH_TYPE AS VARCHAR) AS CH_TYPE,
		CAST(PART AS VARCHAR) AS PART,
		CAST(RESET_COUNT AS NUMBER(38,10)) AS RESET_COUNT,
		CAST(RESET_DATE AS TIMESTAMP_NTZ) AS RESET_DATE,
		WW,
		FAB_ENTITY
	FROM transform_data
)

SELECT * FROM type_data