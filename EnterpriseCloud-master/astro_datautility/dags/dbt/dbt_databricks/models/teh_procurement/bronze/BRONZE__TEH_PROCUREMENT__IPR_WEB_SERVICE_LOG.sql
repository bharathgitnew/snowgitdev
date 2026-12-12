/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_WEB_SERVICE_LOG',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["REQUEST_JSON"]', 'STRING') AS REQUEST_JSON,
		try_variant_get(JSONFIELD, '$["EVENT_TYPE"]', 'STRING') AS EVENT_TYPE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["EVENT_TIME"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS EVENT_TIME
	FROM {{ source("IPR", "WEB_SERVICE_LOG") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'WEB_SERVICE_LOG' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		REQUEST_JSON,
		EVENT_TYPE,
		EVENT_TIME
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		REQUEST_JSON,
		EVENT_TYPE,
		CAST(EVENT_TIME AS TIMESTAMP_NTZ) AS EVENT_TIME
	FROM transform_data
)

SELECT * FROM type_data