/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_MATERIAL_MASTER',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["material_number"]', 'STRING') AS MATERIAL_NUMBER,
		try_variant_get(JSONFIELD, '$["material_description"]', 'STRING') AS MATERIAL_DESCRIPTION,
		try_variant_get(JSONFIELD, '$["material_group_text"]', 'STRING') AS MATERIAL_GROUP_TEXT,
		try_variant_get(JSONFIELD, '$["material_group_1"]', 'STRING') AS MATERIAL_GROUP_1,
		try_variant_get(JSONFIELD, '$["material_group_1_text"]', 'STRING') AS MATERIAL_GROUP_1_TEXT,
		try_variant_get(JSONFIELD, '$["material_group_2_text"]', 'STRING') AS MATERIAL_GROUP_2_TEXT,
		try_variant_get(JSONFIELD, '$["standard_cost"]', 'DOUBLE') AS STANDARD_COST,
		try_variant_get(JSONFIELD, '$["sales_price"]', 'DOUBLE') AS SALES_PRICE,
		try_variant_get(JSONFIELD, '$["sales_currency"]', 'STRING') AS SALES_CURRENCY,
		try_variant_get(JSONFIELD, '$["purchase_price"]', 'DOUBLE') AS PURCHASE_PRICE,
		try_variant_get(JSONFIELD, '$["purchase_currency"]', 'STRING') AS PURCHASE_CURRENCY,
		try_variant_get(JSONFIELD, '$["planned_delivery_time_in_days"]', 'NUMBER(38,10)') AS PLANNED_DELIVERY_TIME_IN_DAYS,
		try_variant_get(JSONFIELD, '$["gr_processing_time"]', 'NUMBER(38,10)') AS GR_PROCESSING_TIME,
		try_variant_get(JSONFIELD, '$["base_unit_of_measure"]', 'STRING') AS BASE_UNIT_OF_MEASURE,
		try_variant_get(JSONFIELD, '$["vendor_name"]', 'STRING') AS VENDOR_NAME,
		try_variant_get(JSONFIELD, '$["repair_flag_text"]', 'STRING') AS REPAIR_FLAG_TEXT,
		try_variant_get(JSONFIELD, '$["intel_flag"]', 'STRING') AS INTEL_FLAG,
		try_variant_get(JSONFIELD, '$["intel_flag_text"]', 'STRING') AS INTEL_FLAG_TEXT,
		try_variant_get(JSONFIELD, '$["country_of_origin"]', 'STRING') AS COUNTRY_OF_ORIGIN,
		try_variant_get(JSONFIELD, '$["classification"]', 'STRING') AS CLASSIFICATION,
		try_variant_get(JSONFIELD, '$["leap_flag_text"]', 'STRING') AS LEAP_FLAG_TEXT,
		try_variant_get(JSONFIELD, '$["manufacturer_name"]', 'STRING') AS MANUFACTURER_NAME,
		try_variant_get(JSONFIELD, '$["order_item_name"]', 'STRING') AS ORDER_ITEM_NAME
	FROM {{ source("ADS", "TFF_ANALYTICS_MATERIAL_MASTER") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_MATERIAL_MASTER') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		MATERIAL_NUMBER,
		MATERIAL_DESCRIPTION,
		MATERIAL_GROUP_TEXT,
		MATERIAL_GROUP_1,
		MATERIAL_GROUP_1_TEXT,
		MATERIAL_GROUP_2_TEXT,
		STANDARD_COST,
		SALES_PRICE,
		SALES_CURRENCY,
		PURCHASE_PRICE,
		PURCHASE_CURRENCY,
		PLANNED_DELIVERY_TIME_IN_DAYS,
		GR_PROCESSING_TIME,
		BASE_UNIT_OF_MEASURE,
		VENDOR_NAME,
		REPAIR_FLAG_TEXT,
		INTEL_FLAG,
		INTEL_FLAG_TEXT,
		COUNTRY_OF_ORIGIN,
		CLASSIFICATION,
		LEAP_FLAG_TEXT,
		MANUFACTURER_NAME,
		ORDER_ITEM_NAME
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		MATERIAL_NUMBER,
		MATERIAL_DESCRIPTION,
		MATERIAL_GROUP_TEXT,
		MATERIAL_GROUP_1,
		MATERIAL_GROUP_1_TEXT,
		MATERIAL_GROUP_2_TEXT,
		CAST(STANDARD_COST AS DOUBLE) AS STANDARD_COST,
		CAST(SALES_PRICE AS DOUBLE) AS SALES_PRICE,
		SALES_CURRENCY,
		CAST(PURCHASE_PRICE AS DOUBLE) AS PURCHASE_PRICE,
		PURCHASE_CURRENCY,
		CAST(PLANNED_DELIVERY_TIME_IN_DAYS AS NUMBER(38,10)) AS PLANNED_DELIVERY_TIME_IN_DAYS,
		CAST(GR_PROCESSING_TIME AS NUMBER(38,10)) AS GR_PROCESSING_TIME,
		BASE_UNIT_OF_MEASURE,
		VENDOR_NAME,
		REPAIR_FLAG_TEXT,
		INTEL_FLAG,
		INTEL_FLAG_TEXT,
		COUNTRY_OF_ORIGIN,
		CLASSIFICATION,
		LEAP_FLAG_TEXT,
		MANUFACTURER_NAME,
		ORDER_ITEM_NAME
	FROM transform_data
)

SELECT * FROM type_data