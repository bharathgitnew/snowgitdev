/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_DOWNCHANGESSPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["FAB"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["TXN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS TXN_DATE,
		try_variant_get(JSONFIELD, '$["OLD_ENTITY_STATE"]', 'STRING') AS OLD_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["NEW_ENTITY_STATE"]', 'STRING') AS NEW_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW
	FROM {{ source("ADS", "MADATA_SILVER_DOWNCHANGESSPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_DOWNCHANGESSPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		FAB,
		ENTITY,
		TXN_DATE,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE,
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
		FAB,
		ENTITY,
		CAST(TXN_DATE AS TIMESTAMP_NTZ) AS TXN_DATE,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE,
		WW
	FROM transform_data
)

SELECT * FROM type_data