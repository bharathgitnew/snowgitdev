/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_DOWN_STATES',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["entity_id"]', 'NUMBER(38,10)') AS ENTITY_ID,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["txn_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS TXN_DATE,
		try_variant_get(JSONFIELD, '$["old_entity_state"]', 'STRING') AS OLD_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["new_entity_state"]', 'STRING') AS NEW_ENTITY_STATE
	FROM {{ source("ADS", "TFF_ANALYTICS_DOWN_STATES") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_DOWN_STATES') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		ENTITY_ID,
		TXN_DATE,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE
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
		CAST(ENTITY_ID AS NUMBER(38,10)) AS ENTITY_ID,
		CAST(TXN_DATE AS TIMESTAMP_NTZ) AS TXN_DATE,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE
	FROM transform_data
)

SELECT * FROM type_data