/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_ENTITY_CONFIG',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["entity_id"]', 'NUMBER(38,10)') AS ENTITY_ID,
		try_variant_get(JSONFIELD, '$["latest_ww_id"]', 'NUMBER(38,10)') AS LATEST_WW_ID,
		try_variant_get(JSONFIELD, '$["VFMFGID"]', 'STRING') AS VFMFGID,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["process_nodes"]', 'STRING') AS PROCESS_NODES,
		try_variant_get(JSONFIELD, '$["configured_processes"]', 'STRING') AS CONFIGURED_PROCESSES,
		try_variant_get(JSONFIELD, '$["calculated_process_list"]', 'STRING') AS CALCULATED_PROCESS_LIST
	FROM {{ source("ADS", "TFF_ANALYTICS_ENTITY_CONFIG") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_ENTITY_CONFIG') }} ) 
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
		LATEST_WW_ID,
		VFMFGID,
		CEID,
		PROCESS_NODES,
		CONFIGURED_PROCESSES,
		CALCULATED_PROCESS_LIST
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
		CAST(LATEST_WW_ID AS NUMBER(38,10)) AS LATEST_WW_ID,
		VFMFGID,
		CEID,
		PROCESS_NODES,
		CONFIGURED_PROCESSES,
		CALCULATED_PROCESS_LIST
	FROM transform_data
)

SELECT * FROM type_data