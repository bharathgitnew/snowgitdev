/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_TALLI_ETCH',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["Column 0"]', 'STRING') AS COLUMN_0,
		try_variant_get(JSONFIELD, '$["FAB"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["SHIFT"]', 'STRING') AS SHIFT,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["SHIFT_START"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS SHIFT_START,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["TXN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS TXN_DATE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["END_TIME"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS END_TIME,
		try_variant_get(JSONFIELD, '$["G2G"]', 'STRING') AS G2G,
		try_variant_get(JSONFIELD, '$["CLASS"]', 'STRING') AS CLASS,
		try_variant_get(JSONFIELD, '$["Primary"]', 'STRING') AS PRIMARY,
		try_variant_get(JSONFIELD, '$["Secondary"]', 'STRING') AS SECONDARY,
		try_variant_get(JSONFIELD, '$["COMMENT_SOURCE"]', 'STRING') AS COMMENT_SOURCE,
		try_variant_get(JSONFIELD, '$["COMMENTS"]', 'STRING') AS COMMENTS,
		try_variant_get(JSONFIELD, '$["TOOLSET"]', 'STRING') AS TOOLSET
	FROM {{ source("ADS", "MADATA_SILVER_TALLI_ETCH") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_TALLI_ETCH') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		COLUMN_0,
		FAB,
		ENTITY,
		WW,
		SHIFT,
		SHIFT_START,
		TXN_DATE,
		END_TIME,
		G2G,
		CLASS,
		PRIMARY,
		SECONDARY,
		COMMENT_SOURCE,
		COMMENTS,
		TOOLSET
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		COLUMN_0,
		FAB,
		ENTITY,
		WW,
		SHIFT,
		CAST(SHIFT_START AS TIMESTAMP_NTZ) AS SHIFT_START,
		CAST(TXN_DATE AS TIMESTAMP_NTZ) AS TXN_DATE,
		CAST(END_TIME AS TIMESTAMP_NTZ) AS END_TIME,
		G2G,
		CLASS,
		PRIMARY,
		SECONDARY,
		COMMENT_SOURCE,
		COMMENTS,
		TOOLSET
	FROM transform_data
)

SELECT * FROM type_data