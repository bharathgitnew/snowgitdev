/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_MTBI_SPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["Process Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["Bucket"]', 'STRING') AS BUCKET,
		try_variant_get(JSONFIELD, '$["Failures"]', 'NUMBER(38,10)') AS FAILURES,
		try_variant_get(JSONFIELD, '$["Total_Up_Hours"]', 'DOUBLE') AS TOTAL_UP_HOURS,
		try_variant_get(JSONFIELD, '$["Total_Fail"]', 'NUMBER(38,10)') AS TOTAL_FAIL,
		try_variant_get(JSONFIELD, '$["MTBF"]', 'DOUBLE') AS MTBF,
		try_variant_get(JSONFIELD, '$["Alarm"]', 'STRING') AS ALARM,
		try_variant_get(JSONFIELD, '$["Assist_Count"]', 'NUMBER(38,10)') AS ASSIST_COUNT,
		try_variant_get(JSONFIELD, '$["Total_Assist"]', 'NUMBER(38,10)') AS TOTAL_ASSIST,
		try_variant_get(JSONFIELD, '$["Total_Interrupts"]', 'NUMBER(38,10)') AS TOTAL_INTERRUPTS,
		try_variant_get(JSONFIELD, '$["MTBI"]', 'DOUBLE') AS MTBI
	FROM {{ source("ADS", "MADATA_SILVER_MTBI_SPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_MTBI_SPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		WW,
		LOCATION,
		PROCESS_NODE,
		CEID,
		ENTITY,
		BUCKET,
		FAILURES,
		TOTAL_UP_HOURS,
		TOTAL_FAIL,
		MTBF,
		ALARM,
		ASSIST_COUNT,
		TOTAL_ASSIST,
		TOTAL_INTERRUPTS,
		MTBI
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
		LOCATION,
		PROCESS_NODE,
		CEID,
		ENTITY,
		BUCKET,
		CAST(FAILURES AS NUMBER(38,10)) AS FAILURES,
		CAST(TOTAL_UP_HOURS AS DOUBLE) AS TOTAL_UP_HOURS,
		CAST(TOTAL_FAIL AS NUMBER(38,10)) AS TOTAL_FAIL,
		CAST(MTBF AS DOUBLE) AS MTBF,
		ALARM,
		CAST(ASSIST_COUNT AS NUMBER(38,10)) AS ASSIST_COUNT,
		CAST(TOTAL_ASSIST AS NUMBER(38,10)) AS TOTAL_ASSIST,
		CAST(TOTAL_INTERRUPTS AS NUMBER(38,10)) AS TOTAL_INTERRUPTS,
		CAST(MTBI AS DOUBLE) AS MTBI
	FROM transform_data
)

SELECT * FROM type_data