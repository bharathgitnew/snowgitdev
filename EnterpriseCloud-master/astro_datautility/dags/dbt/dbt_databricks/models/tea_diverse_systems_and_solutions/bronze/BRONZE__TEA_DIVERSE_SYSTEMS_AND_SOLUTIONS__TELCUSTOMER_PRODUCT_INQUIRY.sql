/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TELCUSTOMER_PRODUCT_INQUIRY',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["USERID"]', 'STRING') AS USERID,
		try_variant_get(JSONFIELD, '$["SERIAL_NBR"]', 'STRING') AS SERIAL_NBR,
		try_variant_get(JSONFIELD, '$["REASON"]', 'STRING') AS REASON,
		try_variant_get(JSONFIELD, '$["PART_NBR"]', 'STRING') AS PART_NBR,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["REQUEST_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS REQUEST_DT,
		try_variant_get(JSONFIELD, '$["QTY"]', 'NUMBER(38,10)') AS QTY,
		try_variant_get(JSONFIELD, '$["MODEL"]', 'STRING') AS MODEL,
		try_variant_get(JSONFIELD, '$["HOW_HEAR"]', 'STRING') AS HOW_HEAR,
		try_variant_get(JSONFIELD, '$["ADDITIONAL_INFO"]', 'STRING') AS ADDITIONAL_INFO,
		try_variant_get(JSONFIELD, '$["INQUIRY_ID"]', 'NUMBER(38,10)') AS INQUIRY_ID,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["INQUIRY_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS INQUIRY_DT
	FROM {{ source("TELCUSTOMER_DIVERSESYSTEMS", "PRODUCT_INQUIRY") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('TELCUSTOMER_DIVERSESYSTEMS', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'PRODUCT_INQUIRY' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		USERID,
		SERIAL_NBR,
		REASON,
		PART_NBR,
		REQUEST_DT,
		QTY,
		MODEL,
		HOW_HEAR,
		ADDITIONAL_INFO,
		INQUIRY_ID,
		INQUIRY_DT
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		USERID,
		SERIAL_NBR,
		REASON,
		PART_NBR,
		CAST(REQUEST_DT AS TIMESTAMP_NTZ) AS REQUEST_DT,
		CAST(QTY AS NUMBER(38,10)) AS QTY,
		MODEL,
		HOW_HEAR,
		ADDITIONAL_INFO,
		CAST(INQUIRY_ID AS NUMBER(38,10)) AS INQUIRY_ID,
		CAST(INQUIRY_DT AS TIMESTAMP_NTZ) AS INQUIRY_DT
	FROM transform_data
)

SELECT * FROM type_data