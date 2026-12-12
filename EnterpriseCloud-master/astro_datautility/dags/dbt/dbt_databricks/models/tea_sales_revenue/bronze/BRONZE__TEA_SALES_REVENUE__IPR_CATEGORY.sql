/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_CATEGORY',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["CATEGORY_ID"]', 'NUMBER(38,10)') AS CATEGORY_ID,
		try_variant_get(JSONFIELD, '$["CODE"]', 'STRING') AS CODE,
		try_variant_get(JSONFIELD, '$["DESCRIPTION"]', 'STRING') AS DESCRIPTION,
		try_variant_get(JSONFIELD, '$["ACTIVE"]', 'BOOLEAN') AS ACTIVE
	FROM {{ source("IPR", "CATEGORY") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'CATEGORY' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		CATEGORY_ID,
		CODE,
		DESCRIPTION,
		ACTIVE
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(CATEGORY_ID AS NUMBER(38,10)) AS CATEGORY_ID,
		CODE,
		DESCRIPTION,
		CAST(ACTIVE AS BOOLEAN) AS ACTIVE
	FROM transform_data
)

SELECT * FROM type_data