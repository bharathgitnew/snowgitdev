/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='QVICS_NEW_V_PROGRESS_STATUSES',
	transient=false,
	tags=["QVICS"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ApplicationID"]', 'NUMBER(38,10)') AS APPLICATIONID,
		try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["MasterCategoryID"]', 'NUMBER(38,10)') AS MASTERCATEGORYID,
		try_variant_get(JSONFIELD, '$["KeyID"]', 'NUMBER(38,10)') AS KEYID,
		try_variant_get(JSONFIELD, '$["Name_J"]', 'STRING') AS NAME_J,
		try_variant_get(JSONFIELD, '$["Name_E"]', 'STRING') AS NAME_E,
		try_variant_get(JSONFIELD, '$["IsActive"]', 'BOOLEAN') AS ISACTIVE,
		try_variant_get(JSONFIELD, '$["Precedence"]', 'NUMBER(38,10)') AS PRECEDENCE
	FROM {{ source("QVICS", "V_MASTER_ITEMS") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('QVICS', 'CONTROLTABLE') }} WHERE TABLE_NAME ilike 'V_MASTER_ITEMS' ) 
	AND MASTERCATEGORYID = '28'
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		APPLICATIONID,
		ID,
		MASTERCATEGORYID,
		KEYID,
		NAME_J,
		NAME_E,
		ISACTIVE,
		PRECEDENCE
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(APPLICATIONID AS NUMBER(38,10)) AS APPLICATIONID,
		CAST(ID AS NUMBER(38,10)) AS ID,
		CAST(MASTERCATEGORYID AS NUMBER(38,10)) AS MASTERCATEGORYID,
		CAST(KEYID AS NUMBER(38,10)) AS KEYID,
		NAME_J,
		NAME_E,
		CAST(ISACTIVE AS BOOLEAN) AS ISACTIVE,
		CAST(PRECEDENCE AS NUMBER(38,10)) AS PRECEDENCE
	FROM transform_data
)

SELECT * FROM type_data