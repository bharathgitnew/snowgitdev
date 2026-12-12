/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='IPR_SHIPPING_ROUTE',
	transient=false,
	tags=["IPR"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ROUTE"]', 'STRING') AS ROUTE,
		try_variant_get(JSONFIELD, '$["DESCRIPTION"]', 'STRING') AS DESCRIPTION,
		try_variant_get(JSONFIELD, '$["SORT_ORDER"]', 'NUMBER(38,10)') AS SORT_ORDER,
		try_variant_get(JSONFIELD, '$["ACTIVE"]', 'NUMBER(38,10)') AS ACTIVE
	FROM {{ source("IPR", "SHIPPING_ROUTE") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('IPR', 'CONTROLTABLE') }} WHERE TABLE_NAME = 'SHIPPING_ROUTE' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ROUTE,
		DESCRIPTION,
		SORT_ORDER,
		ACTIVE
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		ROUTE,
		DESCRIPTION,
		CAST(SORT_ORDER AS NUMBER(38,10)) AS SORT_ORDER,
		CAST(ACTIVE AS NUMBER(38,10)) AS ACTIVE
	FROM transform_data
)

SELECT * FROM type_data