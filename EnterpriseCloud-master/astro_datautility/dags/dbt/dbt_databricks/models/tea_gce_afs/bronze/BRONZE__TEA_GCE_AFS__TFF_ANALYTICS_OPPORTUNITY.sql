/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_OPPORTUNITY',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["customer_name"]', 'STRING') AS CUSTOMER_NAME,
		try_variant_get(JSONFIELD, '$["fab"]', 'STRING') AS FAB,
		try_variant_get(JSONFIELD, '$["location"]', 'STRING') AS LOCATION,
		try_variant_get(JSONFIELD, '$["bu_name"]', 'STRING') AS BU_NAME,
		try_variant_get(JSONFIELD, '$["category"]', 'STRING') AS CATEGORY,
		try_variant_get(JSONFIELD, '$["tel_model_name"]', 'STRING') AS TEL_MODEL_NAME,
		try_variant_get(JSONFIELD, '$["model_name"]', 'STRING') AS MODEL_NAME,
		try_variant_get(JSONFIELD, '$["order_item"]', 'STRING') AS ORDER_ITEM,
		try_variant_get(JSONFIELD, '$["opportunity_title_free_text"]', 'STRING') AS OPPORTUNITY_TITLE_FREE_TEXT,
		try_variant_get(JSONFIELD, '$["serial_number"]', 'STRING') AS SERIAL_NUMBER,
		try_variant_get(JSONFIELD, '$["entity"]', 'STRING') AS ENTITY,
		try_variant_get(JSONFIELD, '$["is_loaner"]', 'BOOLEAN') AS IS_LOANER,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["loan_expiration_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS LOAN_EXPIRATION_DATE,
		try_variant_get(JSONFIELD, '$["is_booking_actual"]', 'BOOLEAN') AS IS_BOOKING_ACTUAL,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["tel_ship_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS TEL_SHIP_DATE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["sch_dock_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS SCH_DOCK_DATE,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["dock_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DOCK_DATE,
		try_variant_get(JSONFIELD, '$["account_sales_person"]', 'STRING') AS ACCOUNT_SALES_PERSON,
		try_variant_get(JSONFIELD, '$["account_comments"]', 'STRING') AS ACCOUNT_COMMENTS,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["updated_at"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS UPDATED_AT
	FROM {{ source("ADS", "TFF_ANALYTICS_OPPORTUNITY") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_OPPORTUNITY') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		CUSTOMER_NAME,
		FAB,
		LOCATION,
		BU_NAME,
		CATEGORY,
		TEL_MODEL_NAME,
		MODEL_NAME,
		ORDER_ITEM,
		OPPORTUNITY_TITLE_FREE_TEXT,
		SERIAL_NUMBER,
		ENTITY,
		IS_LOANER,
		LOAN_EXPIRATION_DATE,
		IS_BOOKING_ACTUAL,
		TEL_SHIP_DATE,
		SCH_DOCK_DATE,
		DOCK_DATE,
		ACCOUNT_SALES_PERSON,
		ACCOUNT_COMMENTS,
		UPDATED_AT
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
		CUSTOMER_NAME,
		FAB,
		LOCATION,
		BU_NAME,
		CATEGORY,
		TEL_MODEL_NAME,
		MODEL_NAME,
		ORDER_ITEM,
		OPPORTUNITY_TITLE_FREE_TEXT,
		SERIAL_NUMBER,
		ENTITY,
		CAST(IS_LOANER AS BOOLEAN) AS IS_LOANER,
		CAST(LOAN_EXPIRATION_DATE AS TIMESTAMP_NTZ) AS LOAN_EXPIRATION_DATE,
		CAST(IS_BOOKING_ACTUAL AS BOOLEAN) AS IS_BOOKING_ACTUAL,
		CAST(TEL_SHIP_DATE AS TIMESTAMP_NTZ) AS TEL_SHIP_DATE,
		CAST(SCH_DOCK_DATE AS TIMESTAMP_NTZ) AS SCH_DOCK_DATE,
		CAST(DOCK_DATE AS TIMESTAMP_NTZ) AS DOCK_DATE,
		ACCOUNT_SALES_PERSON,
		ACCOUNT_COMMENTS,
		CAST(UPDATED_AT AS TIMESTAMP_NTZ) AS UPDATED_AT
	FROM transform_data
)

SELECT * FROM type_data