/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TELCUSTOMER_DOCUMENT_VIEWS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["DOC_ID"]', 'NUMBER(38,10)') AS DOC_ID,
		try_variant_get(JSONFIELD, '$["USERID"]', 'NUMBER(38,10)') AS USERID,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["VIEW_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS VIEW_DT
	FROM {{ source("TELCUSTOMER_DIVERSESYSTEMS", "DOCUMENT_VIEWS") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('TELCUSTOMER_DIVERSESYSTEMS', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'DOCUMENT_VIEWS' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		DOC_ID,
		USERID,
		VIEW_DT
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(DOC_ID AS NUMBER(38,10)) AS DOC_ID,
		CAST(USERID AS NUMBER(38,10)) AS USERID,
		CAST(VIEW_DT AS TIMESTAMP_NTZ) AS VIEW_DT
	FROM transform_data
)

SELECT * FROM type_data