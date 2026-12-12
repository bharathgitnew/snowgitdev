/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_ALARM_LIST_ES',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ALMID_Dec"]', 'DOUBLE') AS ALMID_DEC,
		try_variant_get(JSONFIELD, '$["ALMID_Hex"]', 'STRING') AS ALMID_HEX,
		try_variant_get(JSONFIELD, '$["ALCD_Hex"]', 'DOUBLE') AS ALCD_HEX,
		try_variant_get(JSONFIELD, '$["ALMLV"]', 'STRING') AS ALMLV,
		try_variant_get(JSONFIELD, '$["TEXT_j"]', 'STRING') AS TEXT_J,
		try_variant_get(JSONFIELD, '$["TEXT_e"]', 'STRING') AS TEXT_E,
		try_variant_get(JSONFIELD, '$["Report"]', 'STRING') AS REPORT,
		try_variant_get(JSONFIELD, '$["Detect"]', 'STRING') AS DETECT,
		try_variant_get(JSONFIELD, '$["Clear"]', 'STRING') AS CLEAR,
		try_variant_get(JSONFIELD, '$["Buzz"]', 'STRING') AS BUZZ,
		try_variant_get(JSONFIELD, '$["Comment_j"]', 'STRING') AS COMMENT_J,
		try_variant_get(JSONFIELD, '$["Comment_e"]', 'STRING') AS COMMENT_E,
		try_variant_get(JSONFIELD, '$["Description"]', 'STRING') AS DESCRIPTION,
		try_variant_get(JSONFIELD, '$["Cause"]', 'STRING') AS CAUSE,
		try_variant_get(JSONFIELD, '$["Action"]', 'STRING') AS ACTION
	FROM {{ source("ADS", "MADATA_SILVER_ALARM_LIST_ES") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_ALARM_LIST_ES') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ALMID_DEC,
		ALMID_HEX,
		ALCD_HEX,
		ALMLV,
		TEXT_J,
		TEXT_E,
		REPORT,
		DETECT,
		CLEAR,
		BUZZ,
		COMMENT_J,
		COMMENT_E,
		DESCRIPTION,
		CAUSE,
		ACTION
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(ALMID_DEC AS DOUBLE) AS ALMID_DEC,
		ALMID_HEX,
		CAST(ALCD_HEX AS DOUBLE) AS ALCD_HEX,
		ALMLV,
		TEXT_J,
		TEXT_E,
		REPORT,
		DETECT,
		CLEAR,
		BUZZ,
		COMMENT_J,
		COMMENT_E,
		DESCRIPTION,
		CAUSE,
		ACTION
	FROM transform_data
)

SELECT * FROM type_data