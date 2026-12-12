/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TELCUSTOMER_DISTRIBUTION_LIST_MODEL',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["DISTRIBUTION_LIST_ID"]', 'NUMBER(38,10)') AS DISTRIBUTION_LIST_ID,
		try_variant_get(JSONFIELD, '$["MODEL_ID"]', 'STRING') AS MODEL_ID
	FROM {{ source("TELCUSTOMER_DIVERSESYSTEMS", "DISTRIBUTION_LIST_MODEL") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('TELCUSTOMER_DIVERSESYSTEMS', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'DISTRIBUTION_LIST_MODEL' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		DISTRIBUTION_LIST_ID,
		MODEL_ID
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(DISTRIBUTION_LIST_ID AS NUMBER(38,10)) AS DISTRIBUTION_LIST_ID,
		MODEL_ID
	FROM transform_data
)

SELECT * FROM type_data