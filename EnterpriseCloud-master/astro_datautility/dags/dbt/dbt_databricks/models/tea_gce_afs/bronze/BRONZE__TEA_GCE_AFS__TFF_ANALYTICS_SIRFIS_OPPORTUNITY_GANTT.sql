/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_SIRFIS_OPPORTUNITY_GANTT',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["fab"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["entity"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["customer_name"]', 'STRING') AS CUSTOMER_NAME,
		try_variant_get(JSONFIELD, '$["bu_name"]', 'STRING') AS BU_NAME,
		try_variant_get(JSONFIELD, '$["event_type"]', 'STRING') AS EVENT_TYPE,
		try_variant_get(JSONFIELD, '$["tel_model_name"]', 'STRING') AS TEL_MODEL_NAME,
		try_variant_get(JSONFIELD, '$["model_name"]', 'STRING') AS MODEL_NAME,
		try_variant_get(JSONFIELD, '$["ck_description"]', 'STRING') AS CK_DESCRIPTION,
		try_variant_get(JSONFIELD, '$["category"]', 'STRING') AS CATEGORY,
		try_variant_get(JSONFIELD, '$["order_item"]', 'STRING') AS ORDER_ITEM,
		try_variant_get(JSONFIELD, '$["opportunity_title_free_text"]', 'STRING') AS OPPORTUNITY_TITLE_FREE_TEXT,
		try_variant_get(JSONFIELD, '$["serial_number"]', 'STRING') AS SERIAL_NUMBER,
		try_variant_get(JSONFIELD, '$["task_name"]', 'STRING') AS TASK_NAME,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["task_start"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS TASK_START,
		try_variant_get(JSONFIELD, '$["duration"]', 'DOUBLE') AS DURATION,
		try_variant_get(JSONFIELD, '$["task_order"]', 'NUMBER(38,10)') AS TASK_ORDER,
		try_variant_get(JSONFIELD, '$["raw_or_projected"]', 'STRING') AS RAW_OR_PROJECTED,
		try_variant_get(JSONFIELD, '$["entity_event"]', 'STRING') AS ENTITY_EVENT
	FROM {{ source("ADS", "TFF_ANALYTICS_SIRFIS_OPPORTUNITY_GANTT") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_SIRFIS_OPPORTUNITY_GANTT') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		FAB,
		ENTITY,
		LOCATION,
		CUSTOMER_NAME,
		BU_NAME,
		EVENT_TYPE,
		TEL_MODEL_NAME,
		MODEL_NAME,
		CK_DESCRIPTION,
		CATEGORY,
		ORDER_ITEM,
		OPPORTUNITY_TITLE_FREE_TEXT,
		SERIAL_NUMBER,
		TASK_NAME,
		TASK_START,
		DURATION,
		TASK_ORDER,
		RAW_OR_PROJECTED,
		ENTITY_EVENT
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
		FAB,
		ENTITY,
		LOCATION,
		CUSTOMER_NAME,
		BU_NAME,
		EVENT_TYPE,
		TEL_MODEL_NAME,
		MODEL_NAME,
		CK_DESCRIPTION,
		CATEGORY,
		ORDER_ITEM,
		OPPORTUNITY_TITLE_FREE_TEXT,
		SERIAL_NUMBER,
		TASK_NAME,
		CAST(TASK_START AS TIMESTAMP_NTZ) AS TASK_START,
		CAST(DURATION AS DOUBLE) AS DURATION,
		CAST(TASK_ORDER AS NUMBER(38,10)) AS TASK_ORDER,
		RAW_OR_PROJECTED,
		ENTITY_EVENT
	FROM transform_data
)

SELECT * FROM type_data