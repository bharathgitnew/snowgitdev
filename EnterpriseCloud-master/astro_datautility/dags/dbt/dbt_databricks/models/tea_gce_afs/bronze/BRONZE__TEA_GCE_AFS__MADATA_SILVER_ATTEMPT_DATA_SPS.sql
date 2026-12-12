/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_ATTEMPT_DATA_SPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["dt_id"]', 'STRING') AS DT_ID,
		try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["Process Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Type"]', 'STRING') AS TYPE,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["Bucket"]', 'STRING') AS BUCKET,
		try_variant_get(JSONFIELD, '$["Attempts"]', 'STRING') AS ATTEMPTS,
		try_variant_get(JSONFIELD, '$["Total_repair_duration"]', 'STRING') AS TOTAL_REPAIR_DURATION
	FROM {{ source("ADS", "MADATA_SILVER_ATTEMPT_DATA_SPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_ATTEMPT_DATA_SPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		WW,
		DT_ID,
		LOCATION,
		PROCESS_NODE,
		CEID,
		TYPE,
		ENTITY,
		BUCKET,
		ATTEMPTS,
		TOTAL_REPAIR_DURATION
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		WW,
		DT_ID,
		LOCATION,
		PROCESS_NODE,
		CEID,
		TYPE,
		ENTITY,
		BUCKET,
		ATTEMPTS,
		TOTAL_REPAIR_DURATION
	FROM transform_data
)

SELECT * FROM type_data