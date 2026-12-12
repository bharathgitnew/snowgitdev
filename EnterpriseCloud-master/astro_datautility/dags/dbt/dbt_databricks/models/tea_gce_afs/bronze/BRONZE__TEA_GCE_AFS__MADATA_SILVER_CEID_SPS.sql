/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_CEID_SPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["FAB"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["VFMFGID"]', 'STRING') AS VFMFGID,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["OWNED_BY"]', 'STRING') AS OWNED_BY,
		try_variant_get(JSONFIELD, '$["CONFIGURED_PROCESSES"]', 'STRING') AS CONFIGURED_PROCESSES,
		try_variant_get(JSONFIELD, '$["CALCULATED_PROCESS_LIST"]', 'STRING') AS CALCULATED_PROCESS_LIST,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW
	FROM {{ source("ADS", "MADATA_SILVER_CEID_SPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_CEID_SPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		FAB,
		ENTITY,
		VFMFGID,
		CEID,
		OWNED_BY,
		CONFIGURED_PROCESSES,
		CALCULATED_PROCESS_LIST,
		WW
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
		ENTITY,
		VFMFGID,
		CEID,
		OWNED_BY,
		CONFIGURED_PROCESSES,
		CALCULATED_PROCESS_LIST,
		WW
	FROM transform_data
)

SELECT * FROM type_data