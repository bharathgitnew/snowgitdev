/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='QVICS_NEW_V_LISTDEPARTMENTS',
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
		try_variant_get(JSONFIELD, '$["BUID"]', 'NUMBER(38,10)') AS BUID,
		try_variant_get(JSONFIELD, '$["DepartmentName_J"]', 'STRING') AS DEPARTMENTNAME_J,
		try_variant_get(JSONFIELD, '$["DepartmentName_E"]', 'STRING') AS DEPARTMENTNAME_E,
		try_variant_get(JSONFIELD, '$["ContactAccount"]', 'STRING') AS CONTACTACCOUNT,
		try_variant_get(JSONFIELD, '$["IsActive"]', 'BOOLEAN') AS ISACTIVE,
		try_variant_get(JSONFIELD, '$["Precedence"]', 'NUMBER(38,10)') AS PRECEDENCE
	FROM {{ source("QVICS", "V_LISTDEPARTMENTS") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('QVICS', 'CONTROLTABLE') }} WHERE TABLE_NAME ilike 'V_LISTDEPARTMENTS' ) 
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
		BUID,
		DEPARTMENTNAME_J,
		DEPARTMENTNAME_E,
		CONTACTACCOUNT,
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
		CAST(BUID AS NUMBER(38,10)) AS BUID,
		DEPARTMENTNAME_J,
		DEPARTMENTNAME_E,
		CONTACTACCOUNT,
		CAST(ISACTIVE AS BOOLEAN) AS ISACTIVE,
		CAST(PRECEDENCE AS NUMBER(38,10)) AS PRECEDENCE
	FROM transform_data
)

SELECT * FROM type_data