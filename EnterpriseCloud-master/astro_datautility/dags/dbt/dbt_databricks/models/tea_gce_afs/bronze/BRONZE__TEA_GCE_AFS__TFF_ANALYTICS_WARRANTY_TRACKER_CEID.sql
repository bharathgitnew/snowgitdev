/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_WARRANTY_TRACKER_CEID',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["fleet_count"]', 'NUMBER(38,10)') AS FLEET_COUNT,
		try_variant_get(JSONFIELD, '$["location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["customer_name"]', 'STRING') AS CUSTOMER_NAME,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["warranty_count"]', 'NUMBER(38,10)') AS WARRANTY_COUNT,
		try_variant_get(JSONFIELD, '$["year"]', 'NUMBER(38,10)') AS YEAR,
		try_variant_get(JSONFIELD, '$["warranty_percent"]', 'DOUBLE') AS WARRANTY_PERCENT
	FROM {{ source("ADS", "TFF_ANALYTICS_WARRANTY_TRACKER_CEID") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_WARRANTY_TRACKER_CEID') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		FLEET_COUNT,
		LOCATION,
		CUSTOMER_NAME,
		CEID,
		WARRANTY_COUNT,
		YEAR,
		WARRANTY_PERCENT
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(FLEET_COUNT AS NUMBER(38,10)) AS FLEET_COUNT,
		LOCATION,
		CUSTOMER_NAME,
		CEID,
		CAST(WARRANTY_COUNT AS NUMBER(38,10)) AS WARRANTY_COUNT,
		CAST(YEAR AS NUMBER(38,10)) AS YEAR,
		CAST(WARRANTY_PERCENT AS DOUBLE) AS WARRANTY_PERCENT
	FROM transform_data
)

SELECT * FROM type_data