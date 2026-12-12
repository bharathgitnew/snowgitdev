/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_DOWN_LP_CAB_SPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["dt_id"]', 'STRING') AS DT_ID,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["TXN_DATE"]', 'STRING') AS TXN_DATE,
		try_variant_get(JSONFIELD, '$["Down_Date"]', 'STRING') AS DOWN_DATE,
		try_variant_get(JSONFIELD, '$["Up_Date"]', 'STRING') AS UP_DATE,
		try_variant_get(JSONFIELD, '$["OLD_ENTITY_STATE"]', 'STRING') AS OLD_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["NEW_ENTITY_STATE"]', 'STRING') AS NEW_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["Event_duration"]', 'STRING') AS EVENT_DURATION,
		try_variant_get(JSONFIELD, '$["Total_duration"]', 'STRING') AS TOTAL_DURATION,
		try_variant_get(JSONFIELD, '$["Event_Duration_MA_Impact"]', 'STRING') AS EVENT_DURATION_MA_IMPACT,
		try_variant_get(JSONFIELD, '$["Total_Duration_MA_Impact"]', 'STRING') AS TOTAL_DURATION_MA_IMPACT,
		try_variant_get(JSONFIELD, '$["MOM"]', 'STRING') AS MOM
	FROM {{ source("ADS", "MADATA_SILVER_DOWN_LP_CAB_SPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_DOWN_LP_CAB_SPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		DT_ID,
		WW,
		ENTITY,
		TXN_DATE,
		DOWN_DATE,
		UP_DATE,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE,
		EVENT_DURATION,
		TOTAL_DURATION,
		EVENT_DURATION_MA_IMPACT,
		TOTAL_DURATION_MA_IMPACT,
		MOM
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		DT_ID,
		WW,
		ENTITY,
		TXN_DATE,
		DOWN_DATE,
		UP_DATE,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE,
		EVENT_DURATION,
		TOTAL_DURATION,
		EVENT_DURATION_MA_IMPACT,
		TOTAL_DURATION_MA_IMPACT,
		MOM
	FROM transform_data
)

SELECT * FROM type_data