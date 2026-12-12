/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_UP_ERRORS_STAGING_SPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["AVAILABILITY"]', 'STRING') AS AVAILABILITY,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["SET_TXN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS SET_TXN_DATE,
		try_variant_get(JSONFIELD, '$["ALARMID"]', 'STRING') AS ALARMID,
		try_variant_get(JSONFIELD, '$["SET_ALARMTXT"]', 'STRING') AS SET_ALARMTXT,
		try_variant_get(JSONFIELD, '$["SUBENT"]', 'STRING') AS SUBENT,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["RESET_TXN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS RESET_TXN_DATE
	FROM {{ source("ADS", "MADATA_SILVER_UP_ERRORS_STAGING_SPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_UP_ERRORS_STAGING_SPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		WW,
		CEID,
		ENTITY,
		AVAILABILITY,
		SET_TXN_DATE,
		ALARMID,
		SET_ALARMTXT,
		SUBENT,
		RESET_TXN_DATE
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
		CEID,
		ENTITY,
		AVAILABILITY,
		CAST(SET_TXN_DATE AS TIMESTAMP_NTZ) AS SET_TXN_DATE,
		ALARMID,
		SET_ALARMTXT,
		SUBENT,
		CAST(RESET_TXN_DATE AS TIMESTAMP_NTZ) AS RESET_TXN_DATE
	FROM transform_data
)

SELECT * FROM type_data