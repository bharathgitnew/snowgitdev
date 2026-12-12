/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_DOWNCOMMENTSSPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["FAB"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DOWN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DOWN_DATE,
		try_variant_get(JSONFIELD, '$["DOWN_EVENT"]', 'STRING') AS DOWN_EVENT,
		try_variant_get(JSONFIELD, '$["DOWN_OLD_ENTITY_STATE"]', 'STRING') AS DOWN_OLD_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["DOWN_NEW_ENTITY_STATE"]', 'STRING') AS DOWN_NEW_ENTITY_STATE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["UP_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS UP_DATE,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["COMMENTS"]', 'STRING') AS COMMENTS,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW
	FROM {{ source("ADS", "MADATA_SILVER_DOWNCOMMENTSSPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_DOWNCOMMENTSSPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		FAB,
		ENTITY,
		DOWN_DATE,
		DOWN_EVENT,
		DOWN_OLD_ENTITY_STATE,
		DOWN_NEW_ENTITY_STATE,
		UP_DATE,
		CEID,
		COMMENTS,
		WW
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		FAB,
		ENTITY,
		CAST(DOWN_DATE AS TIMESTAMP_NTZ) AS DOWN_DATE,
		DOWN_EVENT,
		DOWN_OLD_ENTITY_STATE,
		DOWN_NEW_ENTITY_STATE,
		CAST(UP_DATE AS TIMESTAMP_NTZ) AS UP_DATE,
		CEID,
		COMMENTS,
		WW
	FROM transform_data
)

SELECT * FROM type_data