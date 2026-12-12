/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_ROX_DEFECT_HEADER',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["file_id"]', 'NUMBER(38,10)') AS FILE_ID,
		try_variant_get(JSONFIELD, '$["key_id"]', 'STRING') AS KEY_ID,
		try_variant_get(JSONFIELD, '$["lot_id"]', 'STRING') AS LOT_ID,
		try_variant_get(JSONFIELD, '$["Equipment name"]', 'STRING') AS EQUIPMENT_NAME,
		try_variant_get(JSONFIELD, '$["PM Type"]', 'STRING') AS PM_TYPE,
		try_variant_get(JSONFIELD, '$["Trace Id"]', 'STRING') AS TRACE_ID,
		try_variant_get(JSONFIELD, '$["Trace Count"]', 'STRING') AS TRACE_COUNT,
		try_variant_get(JSONFIELD, '$["Trace Start Date Time"]', 'STRING') AS TRACE_START_DATE_TIME,
		try_variant_get(JSONFIELD, '$["Trace End Date Time"]', 'STRING') AS TRACE_END_DATE_TIME,
		try_variant_get(JSONFIELD, '$["SampleInterval"]', 'STRING') AS SAMPLEINTERVAL,
		try_variant_get(JSONFIELD, '$["Process Recipe Name"]', 'STRING') AS PROCESS_RECIPE_NAME,
		try_variant_get(JSONFIELD, '$["entity"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["good_or_bad"]', 'STRING') AS GOOD_OR_BAD,
		try_variant_get(JSONFIELD, '$["new_or_baseline"]', 'STRING') AS NEW_OR_BASELINE,
		try_variant_get(JSONFIELD, '$["defect_level"]', 'DOUBLE') AS DEFECT_LEVEL,
		try_variant_get(JSONFIELD, '$["slot"]', 'NUMBER(38,10)') AS SLOT,
		try_variant_get(JSONFIELD, '$["file"]', 'STRING') AS FILE,
		try_variant_get(JSONFIELD, '$["slot_file"]', 'NUMBER(38,10)') AS SLOT_FILE
	FROM {{ source("ADS", "TFF_ANALYTICS_ROX_DEFECT_HEADER") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_ROX_DEFECT_HEADER') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		FILE_ID,
		KEY_ID,
		LOT_ID,
		EQUIPMENT_NAME,
		PM_TYPE,
		TRACE_ID,
		TRACE_COUNT,
		TRACE_START_DATE_TIME,
		TRACE_END_DATE_TIME,
		SAMPLEINTERVAL,
		PROCESS_RECIPE_NAME,
		ENTITY,
		GOOD_OR_BAD,
		NEW_OR_BASELINE,
		DEFECT_LEVEL,
		SLOT,
		FILE,
		SLOT_FILE
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(FILE_ID AS NUMBER(38,10)) AS FILE_ID,
		KEY_ID,
		LOT_ID,
		EQUIPMENT_NAME,
		PM_TYPE,
		TRACE_ID,
		TRACE_COUNT,
		TRACE_START_DATE_TIME,
		TRACE_END_DATE_TIME,
		SAMPLEINTERVAL,
		PROCESS_RECIPE_NAME,
		ENTITY,
		GOOD_OR_BAD,
		NEW_OR_BASELINE,
		CAST(DEFECT_LEVEL AS DOUBLE) AS DEFECT_LEVEL,
		CAST(SLOT AS NUMBER(38,10)) AS SLOT,
		FILE,
		CAST(SLOT_FILE AS NUMBER(38,10)) AS SLOT_FILE
	FROM transform_data
)

SELECT * FROM type_data