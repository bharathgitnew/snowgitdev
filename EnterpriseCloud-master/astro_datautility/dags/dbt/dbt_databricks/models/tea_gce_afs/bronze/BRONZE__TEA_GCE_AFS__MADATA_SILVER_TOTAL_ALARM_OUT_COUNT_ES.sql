/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_TOTAL_ALARM_OUT_COUNT_ES',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["Process Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Platform"]', 'STRING') AS PLATFORM,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["Alarm"]', 'STRING') AS ALARM,
		try_variant_get(JSONFIELD, '$["Alarm_Count"]', 'STRING') AS ALARM_COUNT,
		try_variant_get(JSONFIELD, '$["Outs"]', 'STRING') AS OUTS,
		try_variant_get(JSONFIELD, '$["10k_outs"]', 'STRING') AS "10K_OUTS",
		try_variant_get(JSONFIELD, '$["Outs_per_alarm"]', 'STRING') AS OUTS_PER_ALARM,
		try_variant_get(JSONFIELD, '$["10k_Outs_per_alarm"]', 'STRING') AS "10K_OUTS_PER_ALARM",
		try_variant_get(JSONFIELD, '$["Alarm_per_out"]', 'STRING') AS ALARM_PER_OUT,
		try_variant_get(JSONFIELD, '$["Alarm_per_10k"]', 'STRING') AS ALARM_PER_10K
	FROM {{ source("ADS", "MADATA_SILVER_TOTAL_ALARM_OUT_COUNT_ES") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_TOTAL_ALARM_OUT_COUNT_ES') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		WW,
		LOCATION,
		PROCESS_NODE,
		CEID,
		PLATFORM,
		ENTITY,
		ALARM,
		ALARM_COUNT,
		OUTS,
		"10K_OUTS",
		OUTS_PER_ALARM,
		"10K_OUTS_PER_ALARM",
		ALARM_PER_OUT,
		ALARM_PER_10K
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
		LOCATION,
		PROCESS_NODE,
		CEID,
		PLATFORM,
		ENTITY,
		ALARM,
		ALARM_COUNT,
		OUTS,
		"10K_OUTS",
		OUTS_PER_ALARM,
		"10K_OUTS_PER_ALARM",
		ALARM_PER_OUT,
		ALARM_PER_10K
	FROM transform_data
)

SELECT * FROM type_data