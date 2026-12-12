/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_COMMENTSSPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["Column 0"]', 'STRING') AS COLUMN_0,
		try_variant_get(JSONFIELD, '$["FAB"]', 'STRING') AS FAB,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["TXN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS TXN_DATE,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["COMMENTS"]', 'STRING') AS COMMENTS,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW
	FROM {{ source("ADS", "MADATA_SILVER_COMMENTSSPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_COMMENTSSPS') }} ) 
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
		TXN_DATE,
		ENTITY,
		COMMENTS,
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
		COLUMN_0,
		FAB,
		CAST(TXN_DATE AS TIMESTAMP_NTZ) AS TXN_DATE,
		ENTITY,
		COMMENTS,
		WW
	FROM transform_data
)

SELECT * FROM type_data