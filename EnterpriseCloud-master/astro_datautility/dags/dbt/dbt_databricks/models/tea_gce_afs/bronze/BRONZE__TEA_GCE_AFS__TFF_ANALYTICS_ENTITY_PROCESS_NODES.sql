/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_ENTITY_PROCESS_NODES',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["entity_config_id"]', 'NUMBER(38,10)') AS ENTITY_CONFIG_ID,
		try_variant_get(JSONFIELD, '$["process_nodes"]', 'STRING') AS PROCESS_NODES,
		try_variant_get(JSONFIELD, '$["configured"]', 'BOOLEAN') AS CONFIGURED,
		try_variant_get(JSONFIELD, '$["calculated"]', 'BOOLEAN') AS CALCULATED
	FROM {{ source("ADS", "TFF_ANALYTICS_ENTITY_PROCESS_NODES") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_ENTITY_PROCESS_NODES') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		ENTITY_CONFIG_ID,
		PROCESS_NODES,
		CONFIGURED,
		CALCULATED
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
		CAST(ENTITY_CONFIG_ID AS NUMBER(38,10)) AS ENTITY_CONFIG_ID,
		PROCESS_NODES,
		CAST(CONFIGURED AS BOOLEAN) AS CONFIGURED,
		CAST(CALCULATED AS BOOLEAN) AS CALCULATED
	FROM transform_data
)

SELECT * FROM type_data