/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_WORK_ORDERS_ES',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		try_variant_get(JSONFIELD, '$["WOPR"]', 'STRING') AS WOPR,
		try_variant_get(JSONFIELD, '$["ENTITY"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["WOPR_Update"]', 'STRING') AS WOPR_UPDATE,
		try_variant_get(JSONFIELD, '$["WOPR_Created"]', 'STRING') AS WOPR_CREATED,
		try_variant_get(JSONFIELD, '$["Priority"]', 'STRING') AS PRIORITY,
		try_variant_get(JSONFIELD, '$["WO_Source"]', 'STRING') AS WO_SOURCE,
		try_variant_get(JSONFIELD, '$["Passdown"]', 'STRING') AS PASSDOWN,
		try_variant_get(JSONFIELD, '$["Information"]', 'STRING') AS INFORMATION,
		try_variant_get(JSONFIELD, '$["CRM_Type"]', 'STRING') AS CRM_TYPE,
		try_variant_get(JSONFIELD, '$["CRM_End"]', 'STRING') AS CRM_END,
		try_variant_get(JSONFIELD, '$["CRM_Start"]', 'STRING') AS CRM_START,
		try_variant_get(JSONFIELD, '$["CRM_Issue_Date"]', 'STRING') AS CRM_ISSUE_DATE,
		try_variant_get(JSONFIELD, '$["Link"]', 'STRING') AS LINK
	FROM {{ source("ADS", "MADATA_SILVER_WORK_ORDERS_ES") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_WORK_ORDERS_ES') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		WW,
		WOPR,
		ENTITY,
		WOPR_UPDATE,
		WOPR_CREATED,
		PRIORITY,
		WO_SOURCE,
		PASSDOWN,
		INFORMATION,
		CRM_TYPE,
		CRM_END,
		CRM_START,
		CRM_ISSUE_DATE,
		LINK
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
		WOPR,
		ENTITY,
		WOPR_UPDATE,
		WOPR_CREATED,
		PRIORITY,
		WO_SOURCE,
		PASSDOWN,
		INFORMATION,
		CRM_TYPE,
		CRM_END,
		CRM_START,
		CRM_ISSUE_DATE,
		LINK
	FROM transform_data
)

SELECT * FROM type_data