/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_NT333_ECN_TRACKER',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["status_year"]', 'STRING') AS STATUS_YEAR,
		try_variant_get(JSONFIELD, '$["ECN"]', 'STRING') AS ECN,
		try_variant_get(JSONFIELD, '$["change_description"]', 'STRING') AS CHANGE_DESCRIPTION,
		try_variant_get(JSONFIELD, '$["stocking_plan"]', 'STRING') AS STOCKING_PLAN,
		try_variant_get(JSONFIELD, '$["platform"]', 'STRING') AS PLATFORM,
		try_variant_get(JSONFIELD, '$["new_description"]', 'STRING') AS NEW_DESCRIPTION,
		try_variant_get(JSONFIELD, '$["new_parts_number"]', 'STRING') AS NEW_PARTS_NUMBER,
		try_variant_get(JSONFIELD, '$["new_quantity"]', 'STRING') AS NEW_QUANTITY,
		try_variant_get(JSONFIELD, '$["new_reg/sellable"]', 'DOUBLE') AS NEW_REG_SELLABLE,
		try_variant_get(JSONFIELD, '$["new_stock"]', 'DOUBLE') AS NEW_STOCK,
		try_variant_get(JSONFIELD, '$["new_GBOM"]', 'DOUBLE') AS NEW_GBOM,
		try_variant_get(JSONFIELD, '$["notes"]', 'DOUBLE') AS NOTES,
		try_variant_get(JSONFIELD, '$["request_stock"]', 'DOUBLE') AS REQUEST_STOCK,
		try_variant_get(JSONFIELD, '$["old_description"]', 'STRING') AS OLD_DESCRIPTION,
		try_variant_get(JSONFIELD, '$["old_parts_number"]', 'STRING') AS OLD_PARTS_NUMBER,
		try_variant_get(JSONFIELD, '$["old_quantity"]', 'STRING') AS OLD_QUANTITY,
		try_variant_get(JSONFIELD, '$["old_reg/sellable"]', 'DOUBLE') AS OLD_REG_SELLABLE,
		try_variant_get(JSONFIELD, '$["old_stock"]', 'DOUBLE') AS OLD_STOCK,
		try_variant_get(JSONFIELD, '$["old_GBOM"]', 'DOUBLE') AS OLD_GBOM
	FROM {{ source("ADS", "TFF_ANALYTICS_NT333_ECN_TRACKER") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_NT333_ECN_TRACKER') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		STATUS_YEAR,
		ECN,
		CHANGE_DESCRIPTION,
		STOCKING_PLAN,
		PLATFORM,
		NEW_DESCRIPTION,
		NEW_PARTS_NUMBER,
		NEW_QUANTITY,
		NEW_REG_SELLABLE,
		NEW_STOCK,
		NEW_GBOM,
		NOTES,
		REQUEST_STOCK,
		OLD_DESCRIPTION,
		OLD_PARTS_NUMBER,
		OLD_QUANTITY,
		OLD_REG_SELLABLE,
		OLD_STOCK,
		OLD_GBOM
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
		STATUS_YEAR,
		ECN,
		CHANGE_DESCRIPTION,
		STOCKING_PLAN,
		PLATFORM,
		NEW_DESCRIPTION,
		NEW_PARTS_NUMBER,
		NEW_QUANTITY,
		CAST(NEW_REG_SELLABLE AS DOUBLE) AS NEW_REG_SELLABLE,
		CAST(NEW_STOCK AS DOUBLE) AS NEW_STOCK,
		CAST(NEW_GBOM AS DOUBLE) AS NEW_GBOM,
		CAST(NOTES AS DOUBLE) AS NOTES,
		CAST(REQUEST_STOCK AS DOUBLE) AS REQUEST_STOCK,
		OLD_DESCRIPTION,
		OLD_PARTS_NUMBER,
		OLD_QUANTITY,
		CAST(OLD_REG_SELLABLE AS DOUBLE) AS OLD_REG_SELLABLE,
		CAST(OLD_STOCK AS DOUBLE) AS OLD_STOCK,
		CAST(OLD_GBOM AS DOUBLE) AS OLD_GBOM
	FROM transform_data
)

SELECT * FROM type_data