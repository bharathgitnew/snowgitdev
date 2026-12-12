/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_IPR_PENDING_APPROVAL',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["HEADER_ID"]', 'NUMBER(38,10)') AS HEADER_ID,
		try_variant_get(JSONFIELD, '$["EMPLOYEE_ID"]', 'STRING') AS EMPLOYEE_ID,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["SUBMITTED_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS SUBMITTED_DT,
		try_variant_get(JSONFIELD, '$["MACHINE_DOWN"]', 'STRING') AS MACHINE_DOWN,
		try_variant_get(JSONFIELD, '$["URGENCY"]', 'STRING') AS URGENCY,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["REQUIRED_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS REQUIRED_DT,
		try_variant_get(JSONFIELD, '$["JUSTIFICATION"]', 'STRING') AS JUSTIFICATION,
		try_variant_get(JSONFIELD, '$["EMAIL"]', 'STRING') AS EMAIL
	FROM {{ source("IPR", "IPR_PENDING_APPROVAL") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'IPR_PENDING_APPROVAL' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		HEADER_ID,
		EMPLOYEE_ID,
		SUBMITTED_DT,
		MACHINE_DOWN,
		URGENCY,
		REQUIRED_DT,
		JUSTIFICATION,
		EMAIL
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(HEADER_ID AS NUMBER(38,10)) AS HEADER_ID,
		EMPLOYEE_ID,
		CAST(SUBMITTED_DT AS DATE) AS SUBMITTED_DT,
		MACHINE_DOWN,
		URGENCY,
		CAST(REQUIRED_DT AS DATE) AS REQUIRED_DT,
		JUSTIFICATION,
		EMAIL
	FROM transform_data
)

SELECT * FROM type_data