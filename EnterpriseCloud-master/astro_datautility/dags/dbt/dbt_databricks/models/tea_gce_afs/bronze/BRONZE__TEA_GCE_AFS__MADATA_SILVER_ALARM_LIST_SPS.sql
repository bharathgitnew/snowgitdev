/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_ALARM_LIST_SPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ERRID"]', 'STRING') AS ERRID,
		try_variant_get(JSONFIELD, '$["AlarmName"]', 'STRING') AS ALARMNAME,
		try_variant_get(JSONFIELD, '$["AlarmDetail"]', 'STRING') AS ALARMDETAIL,
		try_variant_get(JSONFIELD, '$["Level"]', 'STRING') AS LEVEL,
		try_variant_get(JSONFIELD, '$["AlarmCode"]', 'STRING') AS ALARMCODE,
		try_variant_get(JSONFIELD, '$["Recovery"]', 'STRING') AS RECOVERY,
		try_variant_get(JSONFIELD, '$["Recovery during Processing"]', 'STRING') AS RECOVERY_DURING_PROCESSING,
		try_variant_get(JSONFIELD, '$["Automatic Recovery"]', 'STRING') AS AUTOMATIC_RECOVERY,
		try_variant_get(JSONFIELD, '$["Alarm Level"]', 'STRING') AS ALARM_LEVEL
	FROM {{ source("ADS", "MADATA_SILVER_ALARM_LIST_SPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_ALARM_LIST_SPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ERRID,
		ALARMNAME,
		ALARMDETAIL,
		LEVEL,
		ALARMCODE,
		RECOVERY,
		RECOVERY_DURING_PROCESSING,
		AUTOMATIC_RECOVERY,
		ALARM_LEVEL
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		ERRID,
		ALARMNAME,
		ALARMDETAIL,
		LEVEL,
		ALARMCODE,
		RECOVERY,
		RECOVERY_DURING_PROCESSING,
		AUTOMATIC_RECOVERY,
		ALARM_LEVEL
	FROM transform_data
)

SELECT * FROM type_data