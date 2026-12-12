/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_PMA_LIMITSES',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Type"]', 'STRING') AS TYPE,
		try_variant_get(JSONFIELD, '$["Node"]', 'STRING') AS NODE,
		try_variant_get(JSONFIELD, '$["PMOD Limit"]', 'NUMBER(38,10)') AS PMOD_LIMIT,
		try_variant_get(JSONFIELD, '$["PM Due"]', 'NUMBER(38,10)') AS PM_DUE,
		try_variant_get(JSONFIELD, '$["PM Lower Limit"]', 'NUMBER(38,10)') AS PM_LOWER_LIMIT,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Date Set"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DATE_SET
	FROM {{ source("ADS", "MADATA_SILVER_PMA_LIMITSES") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_PMA_LIMITSES') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		CEID,
		TYPE,
		NODE,
		PMOD_LIMIT,
		PM_DUE,
		PM_LOWER_LIMIT,
		DATE_SET
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CEID,
		TYPE,
		NODE,
		CAST(PMOD_LIMIT AS NUMBER(38,10)) AS PMOD_LIMIT,
		CAST(PM_DUE AS NUMBER(38,10)) AS PM_DUE,
		CAST(PM_LOWER_LIMIT AS NUMBER(38,10)) AS PM_LOWER_LIMIT,
		CAST(DATE_SET AS TIMESTAMP_NTZ) AS DATE_SET
	FROM transform_data
)

SELECT * FROM type_data