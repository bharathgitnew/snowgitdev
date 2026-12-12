/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_USER_INFO',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["USERID"]', 'NUMBER(38,10)') AS USERID,
		try_variant_get(JSONFIELD, '$["EMPLOYEE_ID"]', 'STRING') AS EMPLOYEE_ID
	FROM {{ source("IPR", "USER_INFO") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'USER_INFO' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		USERID,
		EMPLOYEE_ID
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(USERID AS NUMBER(38,10)) AS USERID,
		EMPLOYEE_ID
	FROM transform_data
)

SELECT * FROM type_data