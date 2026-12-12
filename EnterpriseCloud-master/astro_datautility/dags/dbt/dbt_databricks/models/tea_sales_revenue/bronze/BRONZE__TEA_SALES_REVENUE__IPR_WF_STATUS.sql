/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_WF_STATUS',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WF_STATUS_ID"]', 'NUMBER(38,10)') AS WF_STATUS_ID,
		try_variant_get(JSONFIELD, '$["HEADER_ID"]', 'NUMBER(38,10)') AS HEADER_ID,
		try_variant_get(JSONFIELD, '$["STATUS_ID"]', 'NUMBER(38,10)') AS STATUS_ID,
		try_variant_get(JSONFIELD, '$["GROUP_ID"]', 'NUMBER(38,10)') AS GROUP_ID,
		try_variant_get(JSONFIELD, '$["USERID"]', 'NUMBER(38,10)') AS USERID,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["UPDATE_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS UPDATE_DT
	FROM {{ source("IPR", "WF_STATUS") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'WF_STATUS' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		WF_STATUS_ID,
		HEADER_ID,
		STATUS_ID,
		GROUP_ID,
		USERID,
		UPDATE_DT
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(WF_STATUS_ID AS NUMBER(38,10)) AS WF_STATUS_ID,
		CAST(HEADER_ID AS NUMBER(38,10)) AS HEADER_ID,
		CAST(STATUS_ID AS NUMBER(38,10)) AS STATUS_ID,
		CAST(GROUP_ID AS NUMBER(38,10)) AS GROUP_ID,
		CAST(USERID AS NUMBER(38,10)) AS USERID,
		CAST(UPDATE_DT AS TIMESTAMP_NTZ) AS UPDATE_DT
	FROM transform_data
)

SELECT * FROM type_data