/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_DOWN_WINDOW',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["entity_id"]', 'NUMBER(38,10)') AS ENTITY_ID,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["down_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DOWN_DATE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["up_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS UP_DATE,
		try_variant_get(JSONFIELD, '$["down_event"]', 'STRING') AS DOWN_EVENT,
		try_variant_get(JSONFIELD, '$["down_old_entity_state"]', 'STRING') AS DOWN_OLD_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["down_new_entity_state"]', 'STRING') AS DOWN_NEW_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["start_ww"]', 'NUMBER(38,10)') AS START_WW,
		try_variant_get(JSONFIELD, '$["start_day_shift"]', 'STRING') AS START_DAY_SHIFT,
		try_variant_get(JSONFIELD, '$["end_ww"]', 'NUMBER(38,10)') AS END_WW,
		try_variant_get(JSONFIELD, '$["end_day_shift"]', 'STRING') AS END_DAY_SHIFT,
		try_variant_get(JSONFIELD, '$["window_type"]', 'STRING') AS WINDOW_TYPE,
		try_variant_get(JSONFIELD, '$["duration_hr"]', 'DOUBLE') AS DURATION_HR,
		try_variant_get(JSONFIELD, '$["downtime_type"]', 'STRING') AS DOWNTIME_TYPE,
		try_variant_get(JSONFIELD, '$["downtime_class"]', 'STRING') AS DOWNTIME_CLASS,
		try_variant_get(JSONFIELD, '$["downtime_subclass"]', 'STRING') AS DOWNTIME_SUBCLASS,
		try_variant_get(JSONFIELD, '$["details"]', 'STRING') AS DETAILS,
		try_variant_get(JSONFIELD, '$["all_states_in_window"]', 'STRING') AS ALL_STATES_IN_WINDOW,
		try_variant_get(JSONFIELD, '$["new_entity_state"]', 'STRING') AS NEW_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["down_comments"]', 'STRING') AS DOWN_COMMENTS
	FROM {{ source("ADS", "TFF_ANALYTICS_DOWN_WINDOW") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_DOWN_WINDOW') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		ENTITY_ID,
		DOWN_DATE,
		UP_DATE,
		DOWN_EVENT,
		DOWN_OLD_ENTITY_STATE,
		DOWN_NEW_ENTITY_STATE,
		START_WW,
		START_DAY_SHIFT,
		END_WW,
		END_DAY_SHIFT,
		WINDOW_TYPE,
		DURATION_HR,
		DOWNTIME_TYPE,
		DOWNTIME_CLASS,
		DOWNTIME_SUBCLASS,
		DETAILS,
		ALL_STATES_IN_WINDOW,
		NEW_ENTITY_STATE,
		DOWN_COMMENTS
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(ID AS NUMBER(38,10)) AS ID,
		CAST(ENTITY_ID AS NUMBER(38,10)) AS ENTITY_ID,
		CAST(DOWN_DATE AS TIMESTAMP_NTZ) AS DOWN_DATE,
		CAST(UP_DATE AS TIMESTAMP_NTZ) AS UP_DATE,
		DOWN_EVENT,
		DOWN_OLD_ENTITY_STATE,
		DOWN_NEW_ENTITY_STATE,
		CAST(START_WW AS NUMBER(38,10)) AS START_WW,
		START_DAY_SHIFT,
		CAST(END_WW AS NUMBER(38,10)) AS END_WW,
		END_DAY_SHIFT,
		WINDOW_TYPE,
		CAST(DURATION_HR AS DOUBLE) AS DURATION_HR,
		DOWNTIME_TYPE,
		DOWNTIME_CLASS,
		DOWNTIME_SUBCLASS,
		DETAILS,
		ALL_STATES_IN_WINDOW,
		NEW_ENTITY_STATE,
		DOWN_COMMENTS
	FROM transform_data
)

SELECT * FROM type_data