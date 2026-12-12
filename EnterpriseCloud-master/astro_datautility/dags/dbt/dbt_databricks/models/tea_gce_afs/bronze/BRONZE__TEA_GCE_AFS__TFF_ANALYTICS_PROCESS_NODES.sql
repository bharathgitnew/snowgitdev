/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_PROCESS_NODES',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["entity_id"]', 'NUMBER(38,10)') AS ENTITY_ID,
		try_variant_get(JSONFIELD, '$["ww_id"]', 'NUMBER(38,10)') AS WW_ID,
		try_variant_get(JSONFIELD, '$["entity_ww_id"]', 'NUMBER(38,10)') AS ENTITY_WW_ID,
		try_variant_get(JSONFIELD, '$["process_node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["configured"]', 'BOOLEAN') AS CONFIGURED,
		try_variant_get(JSONFIELD, '$["calculated"]', 'BOOLEAN') AS CALCULATED,
		try_variant_get(JSONFIELD, '$["is_current"]', 'BOOLEAN') AS IS_CURRENT
	FROM {{ source("ADS", "TFF_ANALYTICS_PROCESS_NODES") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_PROCESS_NODES') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		ENTITY_ID,
		WW_ID,
		ENTITY_WW_ID,
		PROCESS_NODE,
		CONFIGURED,
		CALCULATED,
		IS_CURRENT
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
		CAST(ENTITY_ID AS NUMBER(38,10)) AS ENTITY_ID,
		CAST(WW_ID AS NUMBER(38,10)) AS WW_ID,
		CAST(ENTITY_WW_ID AS NUMBER(38,10)) AS ENTITY_WW_ID,
		PROCESS_NODE,
		CAST(CONFIGURED AS BOOLEAN) AS CONFIGURED,
		CAST(CALCULATED AS BOOLEAN) AS CALCULATED,
		CAST(IS_CURRENT AS BOOLEAN) AS IS_CURRENT
	FROM transform_data
)

SELECT * FROM type_data