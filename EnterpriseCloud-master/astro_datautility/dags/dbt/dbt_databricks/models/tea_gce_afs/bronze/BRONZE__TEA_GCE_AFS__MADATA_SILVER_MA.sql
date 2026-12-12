/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_MA',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["VFMFGID"]', 'STRING') AS VFMFGID,
		try_variant_get(JSONFIELD, '$["USE_COMPLEXPA"]', 'STRING') AS USE_COMPLEXPA,
		try_variant_get(JSONFIELD, '$["USE_COMPLEX_SUBPARENT"]', 'STRING') AS USE_COMPLEX_SUBPARENT,
		try_variant_get(JSONFIELD, '$["SUB_PARENTS"]', 'STRING') AS SUB_PARENTS,
		try_variant_get(JSONFIELD, '$["MFG_AVAILABILITY"]', 'STRING') AS MFG_AVAILABILITY,
		try_variant_get(JSONFIELD, '$["INCLUDE_IN_REPORT"]', 'STRING') AS INCLUDE_IN_REPORT,
		try_variant_get(JSONFIELD, '$["TEL_MA"]', 'STRING') AS TEL_MA
	FROM {{ source("ADS", "MADATA_SILVER_MA") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_MA') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		WW,
		ENTITY,
		VFMFGID,
		USE_COMPLEXPA,
		USE_COMPLEX_SUBPARENT,
		SUB_PARENTS,
		MFG_AVAILABILITY,
		INCLUDE_IN_REPORT,
		TEL_MA
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		WW,
		ENTITY,
		VFMFGID,
		USE_COMPLEXPA,
		USE_COMPLEX_SUBPARENT,
		SUB_PARENTS,
		MFG_AVAILABILITY,
		INCLUDE_IN_REPORT,
		TEL_MA
	FROM transform_data
)

SELECT * FROM type_data