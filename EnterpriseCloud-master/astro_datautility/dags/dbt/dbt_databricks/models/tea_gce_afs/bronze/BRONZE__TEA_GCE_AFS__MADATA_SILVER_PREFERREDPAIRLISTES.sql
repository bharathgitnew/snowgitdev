/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_PREFERREDPAIRLISTES',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["Bucket 1"]', 'STRING') AS BUCKET_1,
		try_variant_get(JSONFIELD, '$["Bucket 2"]', 'STRING') AS BUCKET_2,
		try_variant_get(JSONFIELD, '$["Bucket 3"]', 'STRING') AS BUCKET_3,
		try_variant_get(JSONFIELD, '$["Bucket 4"]', 'STRING') AS BUCKET_4,
		try_variant_get(JSONFIELD, '$["Bucket 5"]', 'STRING') AS BUCKET_5,
		try_variant_get(JSONFIELD, '$["Bucket 6"]', 'STRING') AS BUCKET_6,
		try_variant_get(JSONFIELD, '$["Prefered Choice"]', 'STRING') AS PREFERED_CHOICE,
		try_variant_get(JSONFIELD, '$["Comment"]', 'STRING') AS COMMENT,
		try_variant_get(JSONFIELD, '$["F9"]', 'STRING') AS F9,
		try_variant_get(JSONFIELD, '$["F10"]', 'STRING') AS F10,
		try_variant_get(JSONFIELD, '$["F11"]', 'STRING') AS F11,
		try_variant_get(JSONFIELD, '$["F12"]', 'STRING') AS F12
	FROM {{ source("ADS", "MADATA_SILVER_PREFERREDPAIRLISTES") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_PREFERREDPAIRLISTES') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		BUCKET_1,
		BUCKET_2,
		BUCKET_3,
		BUCKET_4,
		BUCKET_5,
		BUCKET_6,
		PREFERED_CHOICE,
		COMMENT,
		F9,
		F10,
		F11,
		F12
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		BUCKET_1,
		BUCKET_2,
		BUCKET_3,
		BUCKET_4,
		BUCKET_5,
		BUCKET_6,
		PREFERED_CHOICE,
		COMMENT,
		F9,
		F10,
		F11,
		F12
	FROM transform_data
)

SELECT * FROM type_data