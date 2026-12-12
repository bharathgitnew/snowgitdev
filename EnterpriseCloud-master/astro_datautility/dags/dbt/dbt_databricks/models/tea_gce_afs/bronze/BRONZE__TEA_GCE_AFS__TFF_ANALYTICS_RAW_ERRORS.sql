/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_RAW_ERRORS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["FAB"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["FACILITY"]', 'STRING') AS FACILITY,
		try_variant_get(JSONFIELD, '$["ENT_ALLOWED_VIRTUAL_LINE"]', 'STRING') AS ENT_ALLOWED_VIRTUAL_LINE,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["SET_TXN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS SET_TXN_DATE,
		try_variant_get(JSONFIELD, '$["ALARMID"]', 'NUMBER(38,10)') AS ALARMID,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["RESET_TXN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS RESET_TXN_DATE,
		try_variant_get(JSONFIELD, '$["SET_ALARMTXT"]', 'STRING') AS SET_ALARMTXT,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID
	FROM {{ source("ADS", "TFF_ANALYTICS_RAW_ERRORS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_RAW_ERRORS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		FAB,
		FACILITY,
		ENT_ALLOWED_VIRTUAL_LINE,
		ENTITY,
		SET_TXN_DATE,
		ALARMID,
		RESET_TXN_DATE,
		SET_ALARMTXT,
		CEID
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
		FACILITY,
		ENT_ALLOWED_VIRTUAL_LINE,
		ENTITY,
		CAST(SET_TXN_DATE AS TIMESTAMP_NTZ) AS SET_TXN_DATE,
		CAST(ALARMID AS NUMBER(38,10)) AS ALARMID,
		CAST(RESET_TXN_DATE AS TIMESTAMP_NTZ) AS RESET_TXN_DATE,
		SET_ALARMTXT,
		CEID
	FROM transform_data
)

SELECT * FROM type_data