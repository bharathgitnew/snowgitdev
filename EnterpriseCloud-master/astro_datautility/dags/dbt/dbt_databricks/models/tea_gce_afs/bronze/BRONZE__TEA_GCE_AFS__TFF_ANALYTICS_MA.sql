/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='TFF_ANALYTICS_MA',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["entity_id"]', 'NUMBER(38,10)') AS ENTITY_ID,
		try_variant_get(JSONFIELD, '$["ww_id"]', 'NUMBER(38,10)') AS WW_ID,
		try_variant_get(JSONFIELD, '$["entity_ww_id"]', 'NUMBER(38,10)') AS ENTITY_WW_ID,
		try_variant_get(JSONFIELD, '$["vfmfgid"]', 'STRING') AS VFMFGID,
		try_variant_get(JSONFIELD, '$["mfg_availability"]', 'DOUBLE') AS MFG_AVAILABILITY,
		try_variant_get(JSONFIELD, '$["supplier_mfg_availability"]', 'DOUBLE') AS SUPPLIER_MFG_AVAILABILITY
	FROM {{ source("ADS", "TFF_ANALYTICS_MA") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'TFF_ANALYTICS_MA') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		ENTITY_ID,
		WW_ID,
		ENTITY_WW_ID,
		VFMFGID,
		MFG_AVAILABILITY,
		SUPPLIER_MFG_AVAILABILITY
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
		CAST(ENTITY_ID AS NUMBER(38,10)) AS ENTITY_ID,
		CAST(WW_ID AS NUMBER(38,10)) AS WW_ID,
		CAST(ENTITY_WW_ID AS NUMBER(38,10)) AS ENTITY_WW_ID,
		VFMFGID,
		CAST(MFG_AVAILABILITY AS DOUBLE) AS MFG_AVAILABILITY,
		CAST(SUPPLIER_MFG_AVAILABILITY AS DOUBLE) AS SUPPLIER_MFG_AVAILABILITY
	FROM transform_data
)

SELECT * FROM type_data