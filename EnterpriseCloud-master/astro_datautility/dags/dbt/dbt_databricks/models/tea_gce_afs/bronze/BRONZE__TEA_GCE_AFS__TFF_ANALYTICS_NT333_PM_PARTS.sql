/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_NT333_PM_PARTS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["pm_name"]', 'STRING') AS PM_NAME,
		try_variant_get(JSONFIELD, '$["part_number"]', 'STRING') AS PART_NUMBER,
		try_variant_get(JSONFIELD, '$["part_description"]', 'STRING') AS PART_DESCRIPTION,
		try_variant_get(JSONFIELD, '$["quantity"]', 'NUMBER(38,10)') AS QUANTITY,
		try_variant_get(JSONFIELD, '$["platform_or_chamber"]', 'STRING') AS PLATFORM_OR_CHAMBER,
		try_variant_get(JSONFIELD, '$["process_node"]', 'DOUBLE') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["pm_criteria"]', 'STRING') AS PM_CRITERIA,
		try_variant_get(JSONFIELD, '$["pm_frequency"]', 'STRING') AS PM_FREQUENCY,
		try_variant_get(JSONFIELD, '$["notes"]', 'STRING') AS NOTES
	FROM {{ source("ADS", "TFF_ANALYTICS_NT333_PM_PARTS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_NT333_PM_PARTS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		PM_NAME,
		PART_NUMBER,
		PART_DESCRIPTION,
		QUANTITY,
		PLATFORM_OR_CHAMBER,
		PROCESS_NODE,
		CEID,
		PM_CRITERIA,
		PM_FREQUENCY,
		NOTES
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		PM_NAME,
		PART_NUMBER,
		PART_DESCRIPTION,
		CAST(QUANTITY AS NUMBER(38,10)) AS QUANTITY,
		PLATFORM_OR_CHAMBER,
		CAST(PROCESS_NODE AS DOUBLE) AS PROCESS_NODE,
		CEID,
		PM_CRITERIA,
		PM_FREQUENCY,
		NOTES
	FROM transform_data
)

SELECT * FROM type_data