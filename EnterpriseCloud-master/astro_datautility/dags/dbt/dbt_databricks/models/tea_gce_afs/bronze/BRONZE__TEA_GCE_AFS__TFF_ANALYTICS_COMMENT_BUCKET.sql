/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_COMMENT_BUCKET',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["comment_id"]', 'NUMBER(38,10)') AS COMMENT_ID,
		try_variant_get(JSONFIELD, '$["bucket_map_id"]', 'NUMBER(38,10)') AS BUCKET_MAP_ID
	FROM {{ source("ADS", "TFF_ANALYTICS_COMMENT_BUCKET") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_COMMENT_BUCKET') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		COMMENT_ID,
		BUCKET_MAP_ID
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
		CAST(COMMENT_ID AS NUMBER(38,10)) AS COMMENT_ID,
		CAST(BUCKET_MAP_ID AS NUMBER(38,10)) AS BUCKET_MAP_ID
	FROM transform_data
)

SELECT * FROM type_data