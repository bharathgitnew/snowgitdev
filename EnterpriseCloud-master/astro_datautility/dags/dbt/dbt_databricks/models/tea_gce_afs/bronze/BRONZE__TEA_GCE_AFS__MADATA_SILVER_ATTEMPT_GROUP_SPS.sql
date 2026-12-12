/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_ATTEMPT_GROUP_SPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["Node"]', 'STRING') AS NODE,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["Bucket"]', 'STRING') AS BUCKET,
		try_variant_get(JSONFIELD, '$["Attempt_mean"]', 'DOUBLE') AS ATTEMPT_MEAN,
		try_variant_get(JSONFIELD, '$["13_week"]', 'DOUBLE') AS "13_WEEK",
		try_variant_get(JSONFIELD, '$["4_week"]', 'DOUBLE') AS "4_WEEK"
	FROM {{ source("ADS", "MADATA_SILVER_ATTEMPT_GROUP_SPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_ATTEMPT_GROUP_SPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		WW,
		NODE,
		CEID,
		LOCATION,
		BUCKET,
		ATTEMPT_MEAN,
		"13_WEEK",
		"4_WEEK"
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		WW,
		NODE,
		CEID,
		LOCATION,
		BUCKET,
		CAST(ATTEMPT_MEAN AS DOUBLE) AS ATTEMPT_MEAN,
		CAST("13_WEEK" AS DOUBLE) AS "13_WEEK",
		CAST("4_WEEK" AS DOUBLE) AS "4_WEEK"
	FROM transform_data
)

SELECT * FROM type_data