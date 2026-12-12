/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_ORDER_LINES',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["LINE_ID"]', 'NUMBER(38,10)') AS LINE_ID,
		try_variant_get(JSONFIELD, '$["HEADER_ID"]', 'NUMBER(38,10)') AS HEADER_ID,
		try_variant_get(JSONFIELD, '$["PART_NBR"]', 'STRING') AS PART_NBR,
		try_variant_get(JSONFIELD, '$["PART_DESCR"]', 'STRING') AS PART_DESCR,
		try_variant_get(JSONFIELD, '$["ORDERED_QTY"]', 'NUMBER(38,10)') AS ORDERED_QTY,
		try_variant_get(JSONFIELD, '$["UNIT_COST"]', 'DOUBLE') AS UNIT_COST,
		try_variant_get(JSONFIELD, '$["PART_LIFE"]', 'STRING') AS PART_LIFE,
		try_variant_get(JSONFIELD, '$["PART_ROW_ID"]', 'STRING') AS PART_ROW_ID,
		try_variant_get(JSONFIELD, '$["NCDR_ITEM_NBR"]', 'STRING') AS NCDR_ITEM_NBR
	FROM {{ source("IPR", "ORDER_LINES") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'ORDER_LINES' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		LINE_ID,
		HEADER_ID,
		PART_NBR,
		PART_DESCR,
		ORDERED_QTY,
		UNIT_COST,
		PART_LIFE,
		PART_ROW_ID,
		NCDR_ITEM_NBR
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(LINE_ID AS NUMBER(38,10)) AS LINE_ID,
		CAST(HEADER_ID AS NUMBER(38,10)) AS HEADER_ID,
		PART_NBR,
		PART_DESCR,
		CAST(ORDERED_QTY AS NUMBER(38,10)) AS ORDERED_QTY,
		CAST(UNIT_COST AS DOUBLE) AS UNIT_COST,
		PART_LIFE,
		PART_ROW_ID,
		NCDR_ITEM_NBR
	FROM transform_data
)

SELECT * FROM type_data