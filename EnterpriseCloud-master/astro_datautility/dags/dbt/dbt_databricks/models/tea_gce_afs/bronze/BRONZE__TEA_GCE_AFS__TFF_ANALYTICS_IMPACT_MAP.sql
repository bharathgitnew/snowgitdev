/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_IMPACT_MAP',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["bucket_id"]', 'NUMBER(38,10)') AS BUCKET_ID,
		try_variant_get(JSONFIELD, '$["comment_string"]', 'STRING') AS COMMENT_STRING,
		try_variant_get(JSONFIELD, '$["mom_impact"]', 'STRING') AS MOM_IMPACT,
		try_variant_get(JSONFIELD, '$["response_team"]', 'STRING') AS RESPONSE_TEAM,
		try_variant_get(JSONFIELD, '$["owner"]', 'STRING') AS OWNER,
		try_variant_get(JSONFIELD, '$["action"]', 'STRING') AS ACTION,
		try_variant_get(JSONFIELD, '$["user"]', 'STRING') AS USER,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DATE
	FROM {{ source("ADS", "TFF_ANALYTICS_IMPACT_MAP") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_IMPACT_MAP') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		BUCKET_ID,
		COMMENT_STRING,
		MOM_IMPACT,
		RESPONSE_TEAM,
		OWNER,
		ACTION,
		USER,
		DATE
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
		CAST(BUCKET_ID AS NUMBER(38,10)) AS BUCKET_ID,
		COMMENT_STRING,
		MOM_IMPACT,
		RESPONSE_TEAM,
		OWNER,
		ACTION,
		USER,
		CAST(DATE AS TIMESTAMP_NTZ) AS DATE
	FROM transform_data
)

SELECT * FROM type_data