/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_LONG_DOWN_SPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["dt_id"]', 'STRING') AS DT_ID,
		try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Process Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["Bucket"]', 'STRING') AS BUCKET,
		try_variant_get(JSONFIELD, '$["OLD_ENTITY_STATE"]', 'STRING') AS OLD_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["NEW_ENTITY_STATE"]', 'STRING') AS NEW_ENTITY_STATE,
		try_variant_get(JSONFIELD, '$["Event_duration"]', 'DOUBLE') AS EVENT_DURATION,
		try_variant_get(JSONFIELD, '$["Total_duration"]', 'DOUBLE') AS TOTAL_DURATION,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["TXN_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS TXN_DATE,
		try_variant_get(JSONFIELD, '$["Attempts"]', 'NUMBER(38,10)') AS ATTEMPTS,
		try_variant_get(JSONFIELD, '$["Long_Down"]', 'STRING') AS LONG_DOWN,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Down_Date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DOWN_DATE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Up_Date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS UP_DATE,
		try_variant_get(JSONFIELD, '$["Longest_event"]', 'DOUBLE') AS LONGEST_EVENT,
		try_variant_get(JSONFIELD, '$["is_longest"]', 'STRING') AS IS_LONGEST,
		try_variant_get(JSONFIELD, '$["Longest_bucket"]', 'STRING') AS LONGEST_BUCKET,
		try_variant_get(JSONFIELD, '$["New_State_concat"]', 'STRING') AS NEW_STATE_CONCAT,
		try_variant_get(JSONFIELD, '$["Resolved"]', 'STRING') AS RESOLVED,
		try_variant_get(JSONFIELD, '$["index"]', 'DOUBLE') AS INDEX,
		try_variant_get(JSONFIELD, '$["Resolved_percentage"]', 'DOUBLE') AS RESOLVED_PERCENTAGE,
		try_variant_get(JSONFIELD, '$["Rolling"]', 'DOUBLE') AS ROLLING
	FROM {{ source("ADS", "MADATA_SILVER_LONG_DOWN_SPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_LONG_DOWN_SPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		DT_ID,
		LOCATION,
		ENTITY,
		CEID,
		PROCESS_NODE,
		WW,
		BUCKET,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE,
		EVENT_DURATION,
		TOTAL_DURATION,
		TXN_DATE,
		ATTEMPTS,
		LONG_DOWN,
		DOWN_DATE,
		UP_DATE,
		LONGEST_EVENT,
		IS_LONGEST,
		LONGEST_BUCKET,
		NEW_STATE_CONCAT,
		RESOLVED,
		INDEX,
		RESOLVED_PERCENTAGE,
		ROLLING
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
		LOCATION,
		ENTITY,
		CEID,
		PROCESS_NODE,
		WW,
		BUCKET,
		OLD_ENTITY_STATE,
		NEW_ENTITY_STATE,
		CAST(EVENT_DURATION AS DOUBLE) AS EVENT_DURATION,
		CAST(TOTAL_DURATION AS DOUBLE) AS TOTAL_DURATION,
		CAST(TXN_DATE AS TIMESTAMP_NTZ) AS TXN_DATE,
		CAST(ATTEMPTS AS NUMBER(38,10)) AS ATTEMPTS,
		LONG_DOWN,
		CAST(DOWN_DATE AS TIMESTAMP_NTZ) AS DOWN_DATE,
		CAST(UP_DATE AS TIMESTAMP_NTZ) AS UP_DATE,
		CAST(LONGEST_EVENT AS DOUBLE) AS LONGEST_EVENT,
		IS_LONGEST,
		LONGEST_BUCKET,
		NEW_STATE_CONCAT,
		RESOLVED,
		CAST(INDEX AS DOUBLE) AS INDEX,
		CAST(RESOLVED_PERCENTAGE AS DOUBLE) AS RESOLVED_PERCENTAGE,
		CAST(ROLLING AS DOUBLE) AS ROLLING
	FROM transform_data
)

SELECT * FROM type_data