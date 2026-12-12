/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TELCUSTOMER_PERSONALIZATION',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["USERID"]', 'NUMBER(38,10)') AS USERID,
		try_variant_get(JSONFIELD, '$["ATTRIBUTE"]', 'STRING') AS ATTRIBUTE,
		try_variant_get(JSONFIELD, '$["VALUE"]', 'STRING') AS VALUE
	FROM {{ source("TELCUSTOMER_DIVERSESYSTEMS", "PERSONALIZATION") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('TELCUSTOMER_DIVERSESYSTEMS', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'PERSONALIZATION' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		USERID,
		ATTRIBUTE,
		VALUE
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(USERID AS NUMBER(38,10)) AS USERID,
		ATTRIBUTE,
		VALUE
	FROM transform_data
)

SELECT * FROM type_data