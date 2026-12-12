/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_ADDRESS_BAAN',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ADDRNUMBER"]', 'STRING') AS ADDRNUMBER,
		try_variant_get(JSONFIELD, '$["BAAN_CODE"]', 'STRING') AS BAAN_CODE,
		try_variant_get(JSONFIELD, '$["SHIP_TO_PARTY"]', 'STRING') AS SHIP_TO_PARTY
	FROM {{ source("IPR", "ADDRESS_BAAN") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'ADDRESS_BAAN' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ADDRNUMBER,
		BAAN_CODE,
		SHIP_TO_PARTY
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		ADDRNUMBER,
		BAAN_CODE,
		SHIP_TO_PARTY
	FROM transform_data
)

SELECT * FROM type_data