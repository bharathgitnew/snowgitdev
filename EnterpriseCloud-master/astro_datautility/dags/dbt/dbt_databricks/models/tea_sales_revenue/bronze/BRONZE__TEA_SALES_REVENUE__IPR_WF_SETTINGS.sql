/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_WF_SETTINGS',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WF_ID"]', 'NUMBER(38,10)') AS WF_ID,
		try_variant_get(JSONFIELD, '$["WF_APPROVAL_LEVEL"]', 'NUMBER(38,10)') AS WF_APPROVAL_LEVEL,
		try_variant_get(JSONFIELD, '$["CATEGORY_ID"]', 'NUMBER(38,10)') AS CATEGORY_ID,
		try_variant_get(JSONFIELD, '$["DEPT"]', 'STRING') AS DEPT,
		try_variant_get(JSONFIELD, '$["DEPT_BEGINS_WITH"]', 'STRING') AS DEPT_BEGINS_WITH,
		try_variant_get(JSONFIELD, '$["SEGMENT"]', 'STRING') AS SEGMENT,
		try_variant_get(JSONFIELD, '$["SORT_ORDER"]', 'NUMBER(38,10)') AS SORT_ORDER,
		try_variant_get(JSONFIELD, '$["GROUP_ID"]', 'NUMBER(38,10)') AS GROUP_ID,
		try_variant_get(JSONFIELD, '$["COST"]', 'NUMBER(38,10)') AS COST,
		try_variant_get(JSONFIELD, '$["COMPANY_CODE"]', 'STRING') AS COMPANY_CODE
	FROM {{ source("IPR", "WF_SETTINGS") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'WF_SETTINGS' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		WF_ID,
		WF_APPROVAL_LEVEL,
		CATEGORY_ID,
		DEPT,
		DEPT_BEGINS_WITH,
		SEGMENT,
		SORT_ORDER,
		GROUP_ID,
		COST,
		COMPANY_CODE
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(WF_ID AS NUMBER(38,10)) AS WF_ID,
		CAST(WF_APPROVAL_LEVEL AS NUMBER(38,10)) AS WF_APPROVAL_LEVEL,
		CAST(CATEGORY_ID AS NUMBER(38,10)) AS CATEGORY_ID,
		DEPT,
		DEPT_BEGINS_WITH,
		SEGMENT,
		CAST(SORT_ORDER AS NUMBER(38,10)) AS SORT_ORDER,
		CAST(GROUP_ID AS NUMBER(38,10)) AS GROUP_ID,
		CAST(COST AS NUMBER(38,10)) AS COST,
		COMPANY_CODE
	FROM transform_data
)

SELECT * FROM type_data