/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_DATE_MODULEDATAES',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Process Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["Type"]', 'STRING') AS TYPE,
		try_variant_get(JSONFIELD, '$["Cu/Non-Cu"]', 'STRING') AS CU_NON_CU,
		try_variant_get(JSONFIELD, '$["Fab"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["Include"]', 'BOOLEAN') AS INCLUDE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Updated"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS UPDATED,
		try_variant_get(JSONFIELD, '$["comment"]', 'STRING') AS COMMENT
	FROM {{ source("ADS", "MADATA_SILVER_DATE_MODULEDATAES") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_DATE_MODULEDATAES') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ENTITY,
		CEID,
		PROCESS_NODE,
		LOCATION,
		TYPE,
		CU_NON_CU,
		FAB,
		INCLUDE,
		UPDATED,
		COMMENT
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		ENTITY,
		CEID,
		PROCESS_NODE,
		LOCATION,
		TYPE,
		CU_NON_CU,
		FAB,
		CAST(INCLUDE AS BOOLEAN) AS INCLUDE,
		CAST(UPDATED AS TIMESTAMP_NTZ) AS UPDATED,
		COMMENT
	FROM transform_data
)

SELECT * FROM type_data