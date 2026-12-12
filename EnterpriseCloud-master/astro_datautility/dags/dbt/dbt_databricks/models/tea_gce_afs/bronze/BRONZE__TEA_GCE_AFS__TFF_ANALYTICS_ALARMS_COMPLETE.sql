/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_ALARMS_COMPLETE',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["alarm_id"]', 'NUMBER(38,10)') AS ALARM_ID,
		try_variant_get(JSONFIELD, '$["alarm_message"]', 'STRING') AS ALARM_MESSAGE,
		try_variant_get(JSONFIELD, '$["alarm_details"]', 'STRING') AS ALARM_DETAILS,
		try_variant_get(JSONFIELD, '$["cause"]', 'STRING') AS CAUSE,
		try_variant_get(JSONFIELD, '$["recovery"]', 'STRING') AS RECOVERY,
		try_variant_get(JSONFIELD, '$["level"]', 'STRING') AS LEVEL,
		try_variant_get(JSONFIELD, '$["ALCD"]', 'NUMBER(38,10)') AS ALCD,
		try_variant_get(JSONFIELD, '$["tool_category"]', 'STRING') AS TOOL_CATEGORY
	FROM {{ source("ADS", "TFF_ANALYTICS_ALARMS_COMPLETE") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_ALARMS_COMPLETE') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		ALARM_ID,
		ALARM_MESSAGE,
		ALARM_DETAILS,
		CAUSE,
		RECOVERY,
		LEVEL,
		ALCD,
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
		CAST(ID AS NUMBER(38,10)) AS ID,
		CAST(ALARM_ID AS NUMBER(38,10)) AS ALARM_ID,
		ALARM_MESSAGE,
		ALARM_DETAILS,
		CAUSE,
		RECOVERY,
		LEVEL,
		CAST(ALCD AS NUMBER(38,10)) AS ALCD,
		TOOL_CATEGORY
	FROM transform_data
)

SELECT * FROM type_data