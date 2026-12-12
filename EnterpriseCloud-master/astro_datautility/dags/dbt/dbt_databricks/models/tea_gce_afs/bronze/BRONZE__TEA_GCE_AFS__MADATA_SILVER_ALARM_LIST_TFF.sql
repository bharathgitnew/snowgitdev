/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_ALARM_LIST_TFF',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ALID_HEX"]', 'STRING') AS ALID_HEX,
		try_variant_get(JSONFIELD, '$["ALID_DEC"]', 'STRING') AS ALID_DEC,
		try_variant_get(JSONFIELD, '$["AlarmMessage"]', 'STRING') AS ALARMMESSAGE,
		try_variant_get(JSONFIELD, '$["AlarmDetails"]', 'STRING') AS ALARMDETAILS,
		try_variant_get(JSONFIELD, '$["Level"]', 'STRING') AS LEVEL,
		try_variant_get(JSONFIELD, '$["ALCD"]', 'STRING') AS ALCD,
		try_variant_get(JSONFIELD, '$["ToolCategory"]', 'STRING') AS TOOLCATEGORY
	FROM {{ source("ADS", "MADATA_SILVER_ALARM_LIST_TFF") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_ALARM_LIST_TFF') }} ) 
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
		TOOLCATEGORY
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
		ALID_DEC,
		ALARMMESSAGE,
		ALARMDETAILS,
		LEVEL,
		ALCD,
		TOOLCATEGORY
	FROM transform_data
)

SELECT * FROM type_data