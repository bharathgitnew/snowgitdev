/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TELCUSTOMER_UGK_ASK_TEL',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["UGK_ID"]', 'NUMBER(38,10)') AS UGK_ID,
		try_variant_get(JSONFIELD, '$["ASK_ID"]', 'NUMBER(38,10)') AS ASK_ID,
		try_variant_get(JSONFIELD, '$["USERID"]', 'NUMBER(38,10)') AS USERID,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["INQUIRY_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS INQUIRY_DT,
		try_variant_get(JSONFIELD, '$["ASK_TEL"]', 'NUMBER(38,10)') AS ASK_TEL,
		try_variant_get(JSONFIELD, '$["USER_COMMENT"]', 'STRING') AS USER_COMMENT
	FROM {{ source("TELCUSTOMER_DIVERSESYSTEMS", "UGK_ASK_TEL") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('TELCUSTOMER_DIVERSESYSTEMS', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'UGK_ASK_TEL' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		UGK_ID,
		ASK_ID,
		USERID,
		INQUIRY_DT,
		ASK_TEL,
		USER_COMMENT
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(UGK_ID AS NUMBER(38,10)) AS UGK_ID,
		CAST(ASK_ID AS NUMBER(38,10)) AS ASK_ID,
		CAST(USERID AS NUMBER(38,10)) AS USERID,
		CAST(INQUIRY_DT AS TIMESTAMP_NTZ) AS INQUIRY_DT,
		CAST(ASK_TEL AS NUMBER(38,10)) AS ASK_TEL,
		USER_COMMENT
	FROM transform_data
)

SELECT * FROM type_data