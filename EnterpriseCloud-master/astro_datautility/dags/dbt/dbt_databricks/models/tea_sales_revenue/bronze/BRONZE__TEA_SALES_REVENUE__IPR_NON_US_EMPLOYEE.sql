/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_NON_US_EMPLOYEE',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["employeeid"]', 'STRING') AS EMPLOYEEID,
		try_variant_get(JSONFIELD, '$["firstname"]', 'STRING') AS FIRSTNAME,
		try_variant_get(JSONFIELD, '$["lastname"]', 'STRING') AS LASTNAME,
		try_variant_get(JSONFIELD, '$["email"]', 'STRING') AS EMAIL,
		try_variant_get(JSONFIELD, '$["deptcode"]', 'STRING') AS DEPTCODE,
		try_variant_get(JSONFIELD, '$["prodlinecode"]', 'STRING') AS PRODLINECODE,
		try_variant_get(JSONFIELD, '$["locationcode"]', 'STRING') AS LOCATIONCODE,
		try_variant_get(JSONFIELD, '$["OffcPhone"]', 'STRING') AS OFFCPHONE,
		try_variant_get(JSONFIELD, '$["Active"]', 'BOOLEAN') AS ACTIVE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["LastUpdated"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS LASTUPDATED,
		try_variant_get(JSONFIELD, '$["company_code"]', 'STRING') AS COMPANY_CODE
	FROM {{ source("IPR", "NON_US_EMPLOYEE") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'NON_US_EMPLOYEE' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		EMPLOYEEID,
		FIRSTNAME,
		LASTNAME,
		EMAIL,
		DEPTCODE,
		PRODLINECODE,
		LOCATIONCODE,
		OFFCPHONE,
		ACTIVE,
		LASTUPDATED,
		COMPANY_CODE
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		EMPLOYEEID,
		FIRSTNAME,
		LASTNAME,
		EMAIL,
		DEPTCODE,
		PRODLINECODE,
		LOCATIONCODE,
		OFFCPHONE,
		CAST(ACTIVE AS BOOLEAN) AS ACTIVE,
		CAST(LASTUPDATED AS TIMESTAMP_NTZ) AS LASTUPDATED,
		COMPANY_CODE
	FROM transform_data
)

SELECT * FROM type_data