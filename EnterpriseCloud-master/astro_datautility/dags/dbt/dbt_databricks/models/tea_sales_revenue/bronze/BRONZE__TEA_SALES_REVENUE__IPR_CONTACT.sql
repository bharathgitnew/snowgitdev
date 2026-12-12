/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_CONTACT',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["CONTACT_TYPE"]', 'STRING') AS CONTACT_TYPE,
		try_variant_get(JSONFIELD, '$["EMAIL_FROM"]', 'STRING') AS EMAIL_FROM,
		try_variant_get(JSONFIELD, '$["EMAIL_TO"]', 'STRING') AS EMAIL_TO,
		try_variant_get(JSONFIELD, '$["EMAIL_CC"]', 'STRING') AS EMAIL_CC,
		try_variant_get(JSONFIELD, '$["EMAIL_BCC"]', 'STRING') AS EMAIL_BCC
	FROM {{ source("IPR", "CONTACT") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'CONTACT' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		CONTACT_TYPE,
		EMAIL_FROM,
		EMAIL_TO,
		EMAIL_CC,
		EMAIL_BCC
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CONTACT_TYPE,
		EMAIL_FROM,
		EMAIL_TO,
		EMAIL_CC,
		EMAIL_BCC
	FROM transform_data
)

SELECT * FROM type_data