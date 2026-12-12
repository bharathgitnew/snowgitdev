/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='merge',
	alias='PARTS_COUNTER_PRODUCTION_PROD_PM_ALL',
	transient=false,
	tags=["PARTS_COUNTER_PRODUCTION"],
	unique_key = ['PM_ALL_ID_INDEX']
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["PM_all_Id_index"]', 'NUMBER(38,10)') AS PM_ALL_ID_INDEX,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Date_load"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DATE_LOAD,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Process_Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["Ch_Type"]', 'STRING') AS CH_TYPE,
		try_variant_get(JSONFIELD, '$["Part"]', 'STRING') AS PART,
		try_variant_get(JSONFIELD, '$["Part_Count"]', 'NUMBER(38,10)') AS PART_COUNT,
		try_variant_get(JSONFIELD, '$["Run_Rate"]', 'NUMBER(38,10)') AS RUN_RATE,
		try_variant_get(JSONFIELD, '$["pm_id"]', 'NUMBER(38,10)') AS PM_ID,
		try_variant_get(JSONFIELD, '$["Reset_Count"]', 'NUMBER(38,10)') AS RESET_COUNT,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Reset_Date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS RESET_DATE,
		try_variant_get(JSONFIELD, '$["PM_Over_Due"]', 'NUMBER(38,10)') AS PM_OVER_DUE,
		try_variant_get(JSONFIELD, '$["PM_Due"]', 'NUMBER(38,10)') AS PM_DUE,
		try_variant_get(JSONFIELD, '$["PM_Lower_Limit"]', 'NUMBER(38,10)') AS PM_LOWER_LIMIT,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["not_date"]', 'BOOLEAN') AS NOT_DATE,
		try_variant_get(JSONFIELD, '$["Reset_WW"]', 'STRING') AS RESET_WW,
		try_variant_get(JSONFIELD, '$["WW_Match"]', 'BOOLEAN') AS WW_MATCH,
		try_variant_get(JSONFIELD, '$["FAB_ENTITY"]', 'STRING') AS FAB_ENTITY
	FROM {{ source("ADS", "PROD_PM_ALL") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('ADS', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'Prod_PM_all' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		PM_ALL_ID_INDEX,
		DATE_LOAD,
		ENTITY,
		CEID,
		PROCESS_NODE,
		CH_TYPE,
		PART,
		PART_COUNT,
		RUN_RATE,
		PM_ID,
		RESET_COUNT,
		RESET_DATE,
		PM_OVER_DUE,
		PM_DUE,
		PM_LOWER_LIMIT,
		WW,
		NOT_DATE,
		RESET_WW,
		WW_MATCH,
		FAB_ENTITY
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(PM_ALL_ID_INDEX AS NUMBER(38,10)) AS PM_ALL_ID_INDEX,
		CAST(DATE_LOAD AS TIMESTAMP_NTZ) AS DATE_LOAD,
		ENTITY,
		CAST(CEID AS VARCHAR) AS CEID,
		PROCESS_NODE,
		CAST(CH_TYPE AS VARCHAR) AS CH_TYPE,
		CAST(PART AS VARCHAR) AS PART,
		CAST(PART_COUNT AS NUMBER(38,10)) AS PART_COUNT,
		CAST(RUN_RATE AS NUMBER(38,10)) AS RUN_RATE,
		CAST(PM_ID AS NUMBER(38,10)) AS PM_ID,
		CAST(RESET_COUNT AS NUMBER(38,10)) AS RESET_COUNT,
		CAST(RESET_DATE AS TIMESTAMP_NTZ) AS RESET_DATE,
		CAST(PM_OVER_DUE AS NUMBER(38,10)) AS PM_OVER_DUE,
		CAST(PM_DUE AS NUMBER(38,10)) AS PM_DUE,
		CAST(PM_LOWER_LIMIT AS NUMBER(38,10)) AS PM_LOWER_LIMIT,
		WW,
		CAST(NOT_DATE AS BOOLEAN) AS NOT_DATE,
		RESET_WW,
		CAST(WW_MATCH AS BOOLEAN) AS WW_MATCH,
		FAB_ENTITY
	FROM transform_data
)

SELECT * FROM type_data