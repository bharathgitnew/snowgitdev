/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_NEW_CATEGORIESCT',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["Impact Categories Used"]', 'STRING') AS IMPACT_CATEGORIES_USED,
		try_variant_get(JSONFIELD, '$["Mom Impact"]', 'STRING') AS MOM_IMPACT,
		try_variant_get(JSONFIELD, '$["Impact Group Name"]', 'STRING') AS IMPACT_GROUP_NAME,
		try_variant_get(JSONFIELD, '$["Response Team"]', 'STRING') AS RESPONSE_TEAM,
		try_variant_get(JSONFIELD, '$["TEL or Non-TEL Owned"]', 'STRING') AS TEL_OR_NON_TEL_OWNED,
		try_variant_get(JSONFIELD, '$["Bucket"]', 'STRING') AS BUCKET,
		try_variant_get(JSONFIELD, '$["Classification"]', 'STRING') AS CLASSIFICATION,
		try_variant_get(JSONFIELD, '$["Buckets suggestions"]', 'STRING') AS BUCKETS_SUGGESTIONS
	FROM {{ source("ADS", "MADATA_SILVER_NEW_CATEGORIESCT") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_NEW_CATEGORIESCT') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		IMPACT_CATEGORIES_USED,
		MOM_IMPACT,
		IMPACT_GROUP_NAME,
		RESPONSE_TEAM,
		TEL_OR_NON_TEL_OWNED,
		BUCKET,
		CLASSIFICATION,
		BUCKETS_SUGGESTIONS
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		IMPACT_CATEGORIES_USED,
		MOM_IMPACT,
		IMPACT_GROUP_NAME,
		RESPONSE_TEAM,
		TEL_OR_NON_TEL_OWNED,
		BUCKET,
		CLASSIFICATION,
		BUCKETS_SUGGESTIONS
	FROM transform_data
)

SELECT * FROM type_data