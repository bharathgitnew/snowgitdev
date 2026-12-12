/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_ALARM_DATA_SPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["SET_TXN_DATE"]', 'STRING') AS SET_TXN_DATE,
		try_variant_get(JSONFIELD, '$["RESET_TXN_DATE"]', 'STRING') AS RESET_TXN_DATE,
		try_variant_get(JSONFIELD, '$["alarm_duration"]', 'STRING') AS ALARM_DURATION,
		try_variant_get(JSONFIELD, '$["ALARMID"]', 'STRING') AS ALARMID,
		try_variant_get(JSONFIELD, '$["Alarm_Level"]', 'STRING') AS ALARM_LEVEL,
		try_variant_get(JSONFIELD, '$["Alarm"]', 'STRING') AS ALARM,
		try_variant_get(JSONFIELD, '$["SET_ALARMTXT"]', 'STRING') AS SET_ALARMTXT,
		try_variant_get(JSONFIELD, '$["id"]', 'STRING') AS ID,
		try_variant_get(JSONFIELD, '$["Interlock_event"]', 'STRING') AS INTERLOCK_EVENT,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["Year"]', 'STRING') AS YEAR,
		try_variant_get(JSONFIELD, '$["Total_Duration"]', 'STRING') AS TOTAL_DURATION,
		try_variant_get(JSONFIELD, '$["Down_Event"]', 'STRING') AS DOWN_EVENT,
		try_variant_get(JSONFIELD, '$["While_Up"]', 'STRING') AS WHILE_UP,
		try_variant_get(JSONFIELD, '$["index"]', 'STRING') AS INDEX,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Process Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["Type"]', 'STRING') AS TYPE,
		try_variant_get(JSONFIELD, '$["MODULE"]', 'STRING') AS MODULE,
		try_variant_get(JSONFIELD, '$["Cu Non-Cu"]', 'STRING') AS CU_NON_CU,
		try_variant_get(JSONFIELD, '$["Team"]', 'STRING') AS TEAM,
		try_variant_get(JSONFIELD, '$["Fab"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["Include"]', 'STRING') AS INCLUDE,
		try_variant_get(JSONFIELD, '$["comment"]', 'STRING') AS COMMENT,
		try_variant_get(JSONFIELD, '$["CEID_Chamber_Count"]', 'STRING') AS CEID_CHAMBER_COUNT,
		try_variant_get(JSONFIELD, '$["Chamber_count"]', 'STRING') AS CHAMBER_COUNT,
		try_variant_get(JSONFIELD, '$["Platform"]', 'STRING') AS PLATFORM
	FROM {{ source("ADS", "MADATA_SILVER_ALARM_DATA_SPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_ALARM_DATA_SPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ENTITY,
		SET_TXN_DATE,
		RESET_TXN_DATE,
		ALARM_DURATION,
		ALARMID,
		ALARM_LEVEL,
		ALARM,
		SET_ALARMTXT,
		ID,
		INTERLOCK_EVENT,
		WW,
		YEAR,
		TOTAL_DURATION,
		DOWN_EVENT,
		WHILE_UP,
		INDEX,
		CEID,
		PROCESS_NODE,
		LOCATION,
		TYPE,
		MODULE,
		CU_NON_CU,
		TEAM,
		FAB,
		INCLUDE,
		COMMENT,
		CEID_CHAMBER_COUNT,
		CHAMBER_COUNT,
		PLATFORM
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
		SET_TXN_DATE,
		RESET_TXN_DATE,
		ALARM_DURATION,
		ALARMID,
		ALARM_LEVEL,
		ALARM,
		SET_ALARMTXT,
		ID,
		INTERLOCK_EVENT,
		WW,
		YEAR,
		TOTAL_DURATION,
		DOWN_EVENT,
		WHILE_UP,
		INDEX,
		CEID,
		PROCESS_NODE,
		LOCATION,
		TYPE,
		MODULE,
		CU_NON_CU,
		TEAM,
		FAB,
		INCLUDE,
		COMMENT,
		CEID_CHAMBER_COUNT,
		CHAMBER_COUNT,
		PLATFORM
	FROM transform_data
)

SELECT * FROM type_data