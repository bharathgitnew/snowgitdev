/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_DATE_MODULEDATASPS',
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
		try_variant_get(JSONFIELD, '$["MODULE"]', 'STRING') AS MODULE,
		try_variant_get(JSONFIELD, '$["Cu Non-Cu"]', 'STRING') AS CU_NON_CU,
		try_variant_get(JSONFIELD, '$["Team"]', 'STRING') AS TEAM,
		try_variant_get(JSONFIELD, '$["Fab"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["Include"]', 'STRING') AS INCLUDE,
		try_variant_get(JSONFIELD, '$["Updated"]', 'STRING') AS UPDATED,
		try_variant_get(JSONFIELD, '$["comment"]', 'STRING') AS COMMENT
	FROM {{ source("ADS", "MADATA_SILVER_DATE_MODULEDATASPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_DATE_MODULEDATASPS') }} ) 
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
		MODULE,
		CU_NON_CU,
		TEAM,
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
		MODULE,
		CU_NON_CU,
		TEAM,
		FAB,
		INCLUDE,
		UPDATED,
		COMMENT
	FROM transform_data
)

SELECT * FROM type_data