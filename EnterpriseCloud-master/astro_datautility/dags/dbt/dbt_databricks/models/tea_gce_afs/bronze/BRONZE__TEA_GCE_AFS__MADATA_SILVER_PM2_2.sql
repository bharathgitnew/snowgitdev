/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_PM2_2',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ALID(HEX)"]', 'STRING') AS ALID_HEX,
		try_variant_get(JSONFIELD, '$["ALID(DEC)"]', 'DOUBLE') AS ALID_DEC,
		try_variant_get(JSONFIELD, '$["AlarmMessage"]', 'STRING') AS ALARMMESSAGE,
		try_variant_get(JSONFIELD, '$["AlarmDetails"]', 'STRING') AS ALARMDETAILS,
		try_variant_get(JSONFIELD, '$["Level"]', 'STRING') AS LEVEL,
		try_variant_get(JSONFIELD, '$["ALCD"]', 'DOUBLE') AS ALCD,
		try_variant_get(JSONFIELD, '$["Buzzer"]', 'STRING') AS BUZZER,
		try_variant_get(JSONFIELD, '$["disclose to host"]', 'STRING') AS DISCLOSE_TO_HOST,
		try_variant_get(JSONFIELD, '$["S5F1 on error happen"]', 'STRING') AS S5F1_ON_ERROR_HAPPEN,
		try_variant_get(JSONFIELD, '$["S6F11 on error happen"]', 'STRING') AS S6F11_ON_ERROR_HAPPEN,
		try_variant_get(JSONFIELD, '$["S6F11 on error clear"]', 'STRING') AS S6F11_ON_ERROR_CLEAR,
		try_variant_get(JSONFIELD, '$["Process Stop"]', 'STRING') AS PROCESS_STOP,
		try_variant_get(JSONFIELD, '$["Tool Category"]', 'STRING') AS TOOL_CATEGORY
	FROM {{ source("ADS", "MADATA_SILVER_PM2_2") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_PM2_2') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ALID_HEX,
		ALID_DEC,
		ALARMMESSAGE,
		ALARMDETAILS,
		LEVEL,
		ALCD,
		BUZZER,
		DISCLOSE_TO_HOST,
		S5F1_ON_ERROR_HAPPEN,
		S6F11_ON_ERROR_HAPPEN,
		S6F11_ON_ERROR_CLEAR,
		PROCESS_STOP,
		TOOL_CATEGORY
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		ALID_HEX,
		CAST(ALID_DEC AS DOUBLE) AS ALID_DEC,
		ALARMMESSAGE,
		ALARMDETAILS,
		LEVEL,
		CAST(ALCD AS DOUBLE) AS ALCD,
		BUZZER,
		DISCLOSE_TO_HOST,
		S5F1_ON_ERROR_HAPPEN,
		S6F11_ON_ERROR_HAPPEN,
		S6F11_ON_ERROR_CLEAR,
		PROCESS_STOP,
		TOOL_CATEGORY
	FROM transform_data
)

SELECT * FROM type_data