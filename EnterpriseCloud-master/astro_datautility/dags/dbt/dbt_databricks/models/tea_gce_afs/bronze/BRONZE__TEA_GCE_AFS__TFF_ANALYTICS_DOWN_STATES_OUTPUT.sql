/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_DOWN_STATES_OUTPUT',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["entity_id"]', 'NUMBER(38,10)') AS ENTITY_ID,
		try_variant_get(JSONFIELD, '$["ww"]', 'NUMBER(38,10)') AS WW,
		try_variant_get(JSONFIELD, '$["ww_id"]', 'NUMBER(38,10)') AS WW_ID,
		try_variant_get(JSONFIELD, '$["entity_ww_id"]', 'NUMBER(38,10)') AS ENTITY_WW_ID,
		try_variant_get(JSONFIELD, '$["downtime_id"]', 'NUMBER(38,10)') AS DOWNTIME_ID,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["txn_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS TXN_DATE,
		try_variant_get(JSONFIELD, '$["old_entity_state"]', 'STRING') AS OLD_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["new_entity_state"]', 'STRING') AS NEW_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["not_green_to_green"]', 'BOOLEAN') AS NOT_GREEN_TO_GREEN,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["down_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DOWN_DATE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["up_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS UP_DATE,
		try_variant_get(JSONFIELD, '$["total_duration"]', 'DOUBLE') AS TOTAL_DURATION,
		try_variant_get(JSONFIELD, '$["event_duration"]', 'DOUBLE') AS EVENT_DURATION,
		try_variant_get(JSONFIELD, '$["event_duration_gantt"]', 'DOUBLE') AS EVENT_DURATION_GANTT,
		try_variant_get(JSONFIELD, '$["intel_owned"]', 'BOOLEAN') AS INTEL_OWNED,
		try_variant_get(JSONFIELD, '$["intel_owned_MA_impact"]', 'DOUBLE') AS INTEL_OWNED_MA_IMPACT,
		try_variant_get(JSONFIELD, '$["comment_string"]', 'STRING') AS COMMENT_STRING,
		try_variant_get(JSONFIELD, '$["comments"]', 'STRING') AS COMMENTS,
		try_variant_get(JSONFIELD, '$["bucket"]', 'STRING') AS BUCKET,
		try_variant_get(JSONFIELD, '$["sub_bucket"]', 'STRING') AS SUB_BUCKET,
		try_variant_get(JSONFIELD, '$["owner"]', 'STRING') AS OWNER
	FROM {{ source("ADS", "TFF_ANALYTICS_DOWN_STATES_OUTPUT") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_DOWN_STATES_OUTPUT') }} ) 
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
		WW,
		WW_ID,
		ENTITY_WW_ID,
		DOWNTIME_ID,
		TXN_DATE,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE,
		NOT_GREEN_TO_GREEN,
		DOWN_DATE,
		UP_DATE,
		TOTAL_DURATION,
		EVENT_DURATION,
		EVENT_DURATION_GANTT,
		INTEL_OWNED,
		INTEL_OWNED_MA_IMPACT,
		COMMENT_STRING,
		COMMENTS,
		BUCKET,
		SUB_BUCKET,
		OWNER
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
		CAST(WW AS NUMBER(38,10)) AS WW,
		CAST(WW_ID AS NUMBER(38,10)) AS WW_ID,
		CAST(ENTITY_WW_ID AS NUMBER(38,10)) AS ENTITY_WW_ID,
		CAST(DOWNTIME_ID AS NUMBER(38,10)) AS DOWNTIME_ID,
		CAST(TXN_DATE AS TIMESTAMP_NTZ) AS TXN_DATE,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE,
		CAST(NOT_GREEN_TO_GREEN AS BOOLEAN) AS NOT_GREEN_TO_GREEN,
		CAST(DOWN_DATE AS TIMESTAMP_NTZ) AS DOWN_DATE,
		CAST(UP_DATE AS TIMESTAMP_NTZ) AS UP_DATE,
		CAST(TOTAL_DURATION AS DOUBLE) AS TOTAL_DURATION,
		CAST(EVENT_DURATION AS DOUBLE) AS EVENT_DURATION,
		CAST(EVENT_DURATION_GANTT AS DOUBLE) AS EVENT_DURATION_GANTT,
		CAST(INTEL_OWNED AS BOOLEAN) AS INTEL_OWNED,
		CAST(INTEL_OWNED_MA_IMPACT AS DOUBLE) AS INTEL_OWNED_MA_IMPACT,
		COMMENT_STRING,
		COMMENTS,
		BUCKET,
		SUB_BUCKET,
		OWNER
	FROM transform_data
)

SELECT * FROM type_data