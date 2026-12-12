/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_ENTITYSTATESTFF',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["Column 0"]', 'STRING') AS COLUMN_0,
		try_variant_get(JSONFIELD, '$["FAB"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["DAY_SHIFT"]', 'STRING') AS DAY_SHIFT,
		try_variant_get(JSONFIELD, '$["ENTITY_STATE"]', 'STRING') AS ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["HOURS_IN_STATE"]', 'DOUBLE') AS HOURS_IN_STATE,
		try_variant_get(JSONFIELD, '$["Total_Hours"]', 'DOUBLE') AS TOTAL_HOURS,
		try_variant_get(JSONFIELD, '$["% in State"]', 'DOUBLE') AS IN_STATE
	FROM {{ source("ADS", "MADATA_SILVER_ENTITYSTATESTFF") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_ENTITYSTATESTFF') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		COLUMN_0,
		FAB,
		WW,
		DAY_SHIFT,
		ENTITY_STATE,
		ENTITY,
		HOURS_IN_STATE,
		TOTAL_HOURS,
		IN_STATE
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		COLUMN_0,
		FAB,
		WW,
		DAY_SHIFT,
		ENTITY_STATE,
		ENTITY,
		CAST(HOURS_IN_STATE AS DOUBLE) AS HOURS_IN_STATE,
		CAST(TOTAL_HOURS AS DOUBLE) AS TOTAL_HOURS,
		CAST(IN_STATE AS DOUBLE) AS IN_STATE
	FROM transform_data
)

SELECT * FROM type_data