/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_ERRORSTFF',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["FAB"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["FACILITY"]', 'STRING') AS FACILITY,
		try_variant_get(JSONFIELD, '$["ENT_ALLOWED_VIRTUAL_LINE"]', 'STRING') AS ENT_ALLOWED_VIRTUAL_LINE,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["SET_TXN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS SET_TXN_DATE,
		try_variant_get(JSONFIELD, '$["ALARMID"]', 'STRING') AS ALARMID,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["RESET_TXN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS RESET_TXN_DATE,
		try_variant_get(JSONFIELD, '$["SET_ALARMTXT"]', 'STRING') AS SET_ALARMTXT,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW
	FROM {{ source("ADS", "MADATA_SILVER_ERRORSTFF") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_ERRORSTFF') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		FAB,
		FACILITY,
		ENT_ALLOWED_VIRTUAL_LINE,
		ENTITY,
		SET_TXN_DATE,
		ALARMID,
		RESET_TXN_DATE,
		SET_ALARMTXT,
		CEID,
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
		CAST(ID AS NUMBER(38,10)) AS ID,
		FAB,
		FACILITY,
		ENT_ALLOWED_VIRTUAL_LINE,
		ENTITY,
		CAST(SET_TXN_DATE AS TIMESTAMP_NTZ) AS SET_TXN_DATE,
		ALARMID,
		CAST(RESET_TXN_DATE AS TIMESTAMP_NTZ) AS RESET_TXN_DATE,
		SET_ALARMTXT,
		CEID,
		WW
	FROM transform_data
)

SELECT * FROM type_data