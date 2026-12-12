/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='PARTS_COUNTER_PRODUCTION_PROD_PM_RESET',
	transient=false,
	tags=["PARTS_COUNTER_PRODUCTION"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["PM_Reset_Id_index"]', 'NUMBER(38,10)') AS PM_RESET_ID_INDEX,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["Process_Node"]', 'STRING') AS PROCESS_NODE,
		try_variant_get(JSONFIELD, '$["CEID"]', 'STRING') AS CEID,
		try_variant_get(JSONFIELD, '$["Ch_Type"]', 'STRING') AS CH_TYPE,
		try_variant_get(JSONFIELD, '$["PM_Reason"]', 'STRING') AS PM_REASON,
		try_variant_get(JSONFIELD, '$["PMA_Count"]', 'NUMBER(38,10)') AS PMA_COUNT,
		try_variant_get(JSONFIELD, '$["Four_wk_Running_Count"]', 'NUMBER(38,10)') AS FOUR_WK_RUNNING_COUNT,
		try_variant_get(JSONFIELD, '$["Total_Count"]', 'NUMBER(38,10)') AS TOTAL_COUNT,
		try_variant_get(JSONFIELD, '$["Four_wk_Running_Total"]', 'NUMBER(38,10)') AS FOUR_WK_RUNNING_TOTAL,
		try_variant_get(JSONFIELD, '$["Rolling"]', 'NUMBER(38,10)') AS ROLLING,
		try_variant_get(JSONFIELD, '$["Four_wk_Mean_Life_new"]', 'NUMBER(38,10)') AS FOUR_WK_MEAN_LIFE_NEW,
		try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS LOCATION
	FROM {{ source("ADS", "PROD_PM_RESET") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('ADS', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'Prod_PM_Reset' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		PM_RESET_ID_INDEX,
		WW,
		PROCESS_NODE,
		CEID,
		CH_TYPE,
		PM_REASON,
		PMA_COUNT,
		FOUR_WK_RUNNING_COUNT,
		TOTAL_COUNT,
		FOUR_WK_RUNNING_TOTAL,
		ROLLING,
		FOUR_WK_MEAN_LIFE_NEW,
		LOCATION
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(PM_RESET_ID_INDEX AS NUMBER(38,10)) AS PM_RESET_ID_INDEX,
		WW,
		PROCESS_NODE,
		CAST(CEID AS VARCHAR) AS CEID,
		CAST(CH_TYPE AS VARCHAR) AS CH_TYPE,
		PM_REASON,
		CAST(PMA_COUNT AS NUMBER(38,10)) AS PMA_COUNT,
		CAST(FOUR_WK_RUNNING_COUNT AS NUMBER(38,10)) AS FOUR_WK_RUNNING_COUNT,
		CAST(TOTAL_COUNT AS NUMBER(38,10)) AS TOTAL_COUNT,
		CAST(FOUR_WK_RUNNING_TOTAL AS NUMBER(38,10)) AS FOUR_WK_RUNNING_TOTAL,
		CAST(ROLLING AS NUMBER(38,10)) AS ROLLING,
		CAST(FOUR_WK_MEAN_LIFE_NEW AS NUMBER(38,10)) AS FOUR_WK_MEAN_LIFE_NEW,
		CAST(LOCATION AS VARCHAR) AS LOCATION
	FROM transform_data
)

SELECT * FROM type_data