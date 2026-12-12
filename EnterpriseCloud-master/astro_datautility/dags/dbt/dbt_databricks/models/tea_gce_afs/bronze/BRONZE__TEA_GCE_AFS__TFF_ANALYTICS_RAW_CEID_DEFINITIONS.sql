/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_RAW_CEID_DEFINITIONS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["FAB"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["WW"]', 'NUMBER(38,10)') AS WW,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["VFMFGID"]', 'STRING') AS VFMFGID,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["OWNED_BY"]', 'STRING') AS OWNED_BY,
		try_variant_get(JSONFIELD, '$["CONFIGURED_PROCESSES"]', 'STRING') AS CONFIGURED_PROCESSES,
		try_variant_get(JSONFIELD, '$["CALCULATED_PROCESS_LIST"]', 'STRING') AS CALCULATED_PROCESS_LIST
	FROM {{ source("ADS", "TFF_ANALYTICS_RAW_CEID_DEFINITIONS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_RAW_CEID_DEFINITIONS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		FAB,
		WW,
		ENTITY,
		VFMFGID,
		CEID,
		OWNED_BY,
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
		FAB,
		CAST(WW AS NUMBER(38,10)) AS WW,
		ENTITY,
		VFMFGID,
		CEID,
		OWNED_BY,
		CONFIGURED_PROCESSES,
		CALCULATED_PROCESS_LIST
	FROM transform_data
)

SELECT * FROM type_data