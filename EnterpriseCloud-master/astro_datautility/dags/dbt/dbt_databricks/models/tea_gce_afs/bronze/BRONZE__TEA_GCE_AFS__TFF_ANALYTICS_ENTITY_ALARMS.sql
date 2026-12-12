/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_ENTITY_ALARMS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["entity_id"]', 'NUMBER(38,10)') AS ENTITY_ID,
		try_variant_get(JSONFIELD, '$["ww_id"]', 'NUMBER(38,10)') AS WW_ID,
		try_variant_get(JSONFIELD, '$["entity_ww_id"]', 'NUMBER(38,10)') AS ENTITY_WW_ID,
		try_variant_get(JSONFIELD, '$["downtime_id"]', 'NUMBER(38,10)') AS DOWNTIME_ID,
		try_variant_get(JSONFIELD, '$["alarm_id"]', 'NUMBER(38,10)') AS ALARM_ID,
		try_variant_get(JSONFIELD, '$["set_alarm_txt"]', 'STRING') AS SET_ALARM_TXT,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["set_txn_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS SET_TXN_DATE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["reset_txn_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS RESET_TXN_DATE,
		try_variant_get(JSONFIELD, '$["duration"]', 'DOUBLE') AS DURATION,
		try_variant_get(JSONFIELD, '$["module"]', 'STRING') AS MODULE,
		try_variant_get(JSONFIELD, '$["key_part"]', 'STRING') AS KEY_PART,
		try_variant_get(JSONFIELD, '$["is_down_cause"]', 'BOOLEAN') AS IS_DOWN_CAUSE
	FROM {{ source("ADS", "TFF_ANALYTICS_ENTITY_ALARMS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_ENTITY_ALARMS') }} ) 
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
		WW_ID,
		ENTITY_WW_ID,
		DOWNTIME_ID,
		ALARM_ID,
		SET_ALARM_TXT,
		SET_TXN_DATE,
		RESET_TXN_DATE,
		DURATION,
		MODULE,
		KEY_PART,
		IS_DOWN_CAUSE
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
		CAST(WW_ID AS NUMBER(38,10)) AS WW_ID,
		CAST(ENTITY_WW_ID AS NUMBER(38,10)) AS ENTITY_WW_ID,
		CAST(DOWNTIME_ID AS NUMBER(38,10)) AS DOWNTIME_ID,
		CAST(ALARM_ID AS NUMBER(38,10)) AS ALARM_ID,
		SET_ALARM_TXT,
		CAST(SET_TXN_DATE AS TIMESTAMP_NTZ) AS SET_TXN_DATE,
		CAST(RESET_TXN_DATE AS TIMESTAMP_NTZ) AS RESET_TXN_DATE,
		CAST(DURATION AS DOUBLE) AS DURATION,
		MODULE,
		KEY_PART,
		CAST(IS_DOWN_CAUSE AS BOOLEAN) AS IS_DOWN_CAUSE
	FROM transform_data
)

SELECT * FROM type_data