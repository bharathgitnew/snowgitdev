/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_STATESSPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["Entity"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["PrimaryDownReason"]', 'STRING') AS PRIMARYDOWNREASON,
		try_variant_get(JSONFIELD, '$["Time"]', 'DOUBLE') AS TIME,
		try_variant_get(JSONFIELD, '$["TOTAL_HOURS"]', 'DOUBLE') AS TOTAL_HOURS,
		try_variant_get(JSONFIELD, '$["%"]', 'DOUBLE') AS PERCENT,
		try_variant_get(JSONFIELD, '$["Process"]', 'STRING') AS PROCESS
	FROM {{ source("ADS", "MADATA_SILVER_STATESSPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_STATESSPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		WW,
		ENTITY,
		PRIMARYDOWNREASON,
		TIME,
		TOTAL_HOURS,
		PERCENT,
		PROCESS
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
		ENTITY,
		PRIMARYDOWNREASON,
		CAST(TIME AS DOUBLE) AS TIME,
		CAST(TOTAL_HOURS AS DOUBLE) AS TOTAL_HOURS,
		CAST(PERCENT AS DOUBLE) AS PERCENT,
		PROCESS
	FROM transform_data
)

SELECT * FROM type_data