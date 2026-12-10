/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_RAW_THICKNESS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["TXN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS TXN_DATE,
		try_variant_get(JSONFIELD, '$["FAB"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["SUBENTITY"]', 'STRING') AS SUBENTITY,
		try_variant_get(JSONFIELD, '$["ATTRIBUTE_NAME"]', 'STRING') AS ATTRIBUTE_NAME,
		try_variant_get(JSONFIELD, '$["TOTALTHICKNESSCOUNTER"]', 'STRING') AS TOTALTHICKNESSCOUNTER,
		try_variant_get(JSONFIELD, '$["ATTRIBUTE_VALUE"]', 'NUMBER(38,10)') AS ATTRIBUTE_VALUE
	FROM {{ source("ADS", "TFF_ANALYTICS_RAW_THICKNESS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_RAW_THICKNESS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me') AS _ROW_HASH,
		TXN_DATE,
		FAB,
		ENTITY,
		SUBENTITY,
		ATTRIBUTE_NAME,
		TOTALTHICKNESSCOUNTER,
		ATTRIBUTE_VALUE
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(TXN_DATE AS TIMESTAMP_NTZ) AS TXN_DATE,
		FAB,
		ENTITY,
		SUBENTITY,
		ATTRIBUTE_NAME,
		TOTALTHICKNESSCOUNTER,
		CAST(ATTRIBUTE_VALUE AS NUMBER(38,10)) AS ATTRIBUTE_VALUE
	FROM transform_data
)

SELECT * FROM type_data