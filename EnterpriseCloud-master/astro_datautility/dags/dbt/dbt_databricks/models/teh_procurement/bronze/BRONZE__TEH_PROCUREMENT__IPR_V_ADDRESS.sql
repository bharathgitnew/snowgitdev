/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_V_ADDRESS',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["addrnumber"]', 'STRING') AS ADDRNUMBER,
		try_variant_get(JSONFIELD, '$["name"]', 'STRING') AS NAME,
		try_variant_get(JSONFIELD, '$["address"]', 'STRING') AS ADDRESS,
		try_variant_get(JSONFIELD, '$["city"]', 'STRING') AS CITY,
		try_variant_get(JSONFIELD, '$["state"]', 'STRING') AS STATE,
		try_variant_get(JSONFIELD, '$["country"]', 'STRING') AS COUNTRY,
		try_variant_get(JSONFIELD, '$["zip"]', 'STRING') AS ZIP,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["last_updated_dt"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS LAST_UPDATED_DT
	FROM {{ source("IPR", "V_ADDRESS") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'v_address' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ADDRNUMBER,
		NAME,
		ADDRESS,
		CITY,
		STATE,
		COUNTRY,
		ZIP,
		LAST_UPDATED_DT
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
		NAME,
		ADDRESS,
		CITY,
		STATE,
		COUNTRY,
		ZIP,
		CAST(LAST_UPDATED_DT AS TIMESTAMP_NTZ) AS LAST_UPDATED_DT
	FROM transform_data
)

SELECT * FROM type_data