/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='QVICS_NEW_V_TROUBLE_OWNERLISTS',
	transient=false,
	tags=["QVICS"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["TroubleID"]', 'NUMBER(38,10)') AS TROUBLEID,
		try_variant_get(JSONFIELD, '$["ownerList"]', 'STRING') AS OWNERLIST,
		try_variant_get(JSONFIELD, '$["ownerNameList"]', 'STRING') AS OWNERNAMELIST
	FROM {{ source("QVICS", "V_TROUBLE_OWNERLISTS") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('QVICS', 'CONTROLTABLE') }} WHERE TABLE_NAME ilike 'V_TROUBLE_OWNERLISTS' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		TROUBLEID,
		OWNERLIST,
		OWNERNAMELIST
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(TROUBLEID AS NUMBER(38,10)) AS TROUBLEID,
		OWNERLIST,
		OWNERNAMELIST
	FROM transform_data
)

SELECT * FROM type_data