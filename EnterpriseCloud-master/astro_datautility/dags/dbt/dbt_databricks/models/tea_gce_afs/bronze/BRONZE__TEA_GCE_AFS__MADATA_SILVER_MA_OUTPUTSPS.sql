/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_MA_OUTPUTSPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Process Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["Type"]', 'STRING') AS TYPE,
		try_variant_get(JSONFIELD, '$["Event_Duration_MA_Impact"]', 'DOUBLE') AS EVENT_DURATION_MA_IMPACT,
		try_variant_get(JSONFIELD, '$["FACTORY_MA"]', 'DOUBLE') AS FACTORY_MA,
		try_variant_get(JSONFIELD, '$["Intel_Owned_MA"]', 'DOUBLE') AS INTEL_OWNED_MA,
		try_variant_get(JSONFIELD, '$["TEL_Adjusted_MA"]', 'DOUBLE') AS TEL_ADJUSTED_MA,
		try_variant_get(JSONFIELD, '$["Sanity_Check"]', 'DOUBLE') AS SANITY_CHECK,
		try_variant_get(JSONFIELD, '$["Sanity_gap"]', 'DOUBLE') AS SANITY_GAP
	FROM {{ source("ADS", "MADATA_SILVER_MA_OUTPUTSPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_MA_OUTPUTSPS') }} ) 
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
		CEID,
		PROCESS_NODE,
		LOCATION,
		TYPE,
		EVENT_DURATION_MA_IMPACT,
		FACTORY_MA,
		INTEL_OWNED_MA,
		TEL_ADJUSTED_MA,
		SANITY_CHECK,
		SANITY_GAP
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
		CEID,
		PROCESS_NODE,
		LOCATION,
		TYPE,
		CAST(EVENT_DURATION_MA_IMPACT AS DOUBLE) AS EVENT_DURATION_MA_IMPACT,
		CAST(FACTORY_MA AS DOUBLE) AS FACTORY_MA,
		CAST(INTEL_OWNED_MA AS DOUBLE) AS INTEL_OWNED_MA,
		CAST(TEL_ADJUSTED_MA AS DOUBLE) AS TEL_ADJUSTED_MA,
		CAST(SANITY_CHECK AS DOUBLE) AS SANITY_CHECK,
		CAST(SANITY_GAP AS DOUBLE) AS SANITY_GAP
	FROM transform_data
)

SELECT * FROM type_data