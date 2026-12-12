/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_DOWNTODOWN_TOOLS_SPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["TXN_DATE"]', 'STRING') AS TXN_DATE,
		try_variant_get(JSONFIELD, '$["OLD_ENTITY_STATE"]', 'STRING') AS OLD_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["NEW_ENTITY_STATE"]', 'STRING') AS NEW_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["Event_duration"]', 'STRING') AS EVENT_DURATION,
		try_variant_get(JSONFIELD, '$["Total_duration"]', 'STRING') AS TOTAL_DURATION,
		try_variant_get(JSONFIELD, '$["Event_Duration_MA_Impact"]', 'STRING') AS EVENT_DURATION_MA_IMPACT,
		try_variant_get(JSONFIELD, '$["Total_Duration_MA_Impact"]', 'STRING') AS TOTAL_DURATION_MA_IMPACT,
		try_variant_get(JSONFIELD, '$["Intel_Owned"]', 'STRING') AS INTEL_OWNED,
		try_variant_get(JSONFIELD, '$["COMMENTS"]', 'STRING') AS COMMENTS,
		try_variant_get(JSONFIELD, '$["Impact Categories Used"]', 'STRING') AS IMPACT_CATEGORIES_USED,
		try_variant_get(JSONFIELD, '$["Bucket"]', 'STRING') AS BUCKET,
		try_variant_get(JSONFIELD, '$["TEL or Non-TEL Owned"]', 'STRING') AS TEL_OR_NON_TEL_OWNED,
		try_variant_get(JSONFIELD, '$["dt_id"]', 'STRING') AS DT_ID,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Process Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["Type"]', 'STRING') AS TYPE,
		try_variant_get(JSONFIELD, '$["MODULE"]', 'STRING') AS MODULE,
		try_variant_get(JSONFIELD, '$["Cu Non-Cu"]', 'STRING') AS CU_NON_CU,
		try_variant_get(JSONFIELD, '$["Fab"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["CEID_Chamber_Count"]', 'STRING') AS CEID_CHAMBER_COUNT,
		try_variant_get(JSONFIELD, '$["Total_Duration_CEID_Impact"]', 'STRING') AS TOTAL_DURATION_CEID_IMPACT,
		try_variant_get(JSONFIELD, '$["Event_Duration_CEID_Impact"]', 'STRING') AS EVENT_DURATION_CEID_IMPACT,
		try_variant_get(JSONFIELD, '$["PM_Event"]', 'STRING') AS PM_EVENT,
		try_variant_get(JSONFIELD, '$["InPM"]', 'STRING') AS INPM,
		try_variant_get(JSONFIELD, '$["Average_Total_PM_duration"]', 'STRING') AS AVERAGE_TOTAL_PM_DURATION,
		try_variant_get(JSONFIELD, '$["Average_InPM_duration"]', 'STRING') AS AVERAGE_INPM_DURATION,
		try_variant_get(JSONFIELD, '$["Team"]', 'STRING') AS TEAM,
		try_variant_get(JSONFIELD, '$["repeat_states"]', 'STRING') AS REPEAT_STATES
	FROM {{ source("ADS", "MADATA_SILVER_DOWNTODOWN_TOOLS_SPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_DOWNTODOWN_TOOLS_SPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ENTITY,
		TXN_DATE,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE,
		WW,
		EVENT_DURATION,
		TOTAL_DURATION,
		EVENT_DURATION_MA_IMPACT,
		TOTAL_DURATION_MA_IMPACT,
		INTEL_OWNED,
		COMMENTS,
		IMPACT_CATEGORIES_USED,
		BUCKET,
		TEL_OR_NON_TEL_OWNED,
		DT_ID,
		CEID,
		PROCESS_NODE,
		LOCATION,
		TYPE,
		MODULE,
		CU_NON_CU,
		FAB,
		CEID_CHAMBER_COUNT,
		TOTAL_DURATION_CEID_IMPACT,
		EVENT_DURATION_CEID_IMPACT,
		PM_EVENT,
		INPM,
		AVERAGE_TOTAL_PM_DURATION,
		AVERAGE_INPM_DURATION,
		TEAM,
		REPEAT_STATES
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
		TXN_DATE,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE,
		WW,
		EVENT_DURATION,
		TOTAL_DURATION,
		EVENT_DURATION_MA_IMPACT,
		TOTAL_DURATION_MA_IMPACT,
		INTEL_OWNED,
		COMMENTS,
		IMPACT_CATEGORIES_USED,
		BUCKET,
		TEL_OR_NON_TEL_OWNED,
		DT_ID,
		CEID,
		PROCESS_NODE,
		LOCATION,
		TYPE,
		MODULE,
		CU_NON_CU,
		FAB,
		CEID_CHAMBER_COUNT,
		TOTAL_DURATION_CEID_IMPACT,
		EVENT_DURATION_CEID_IMPACT,
		PM_EVENT,
		INPM,
		AVERAGE_TOTAL_PM_DURATION,
		AVERAGE_INPM_DURATION,
		TEAM,
		REPEAT_STATES
	FROM transform_data
)

SELECT * FROM type_data