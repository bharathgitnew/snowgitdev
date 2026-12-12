/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='MADATA_SILVER_CONTROLSPS',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["WW"]', 'STRING') AS WW,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Comments"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS COMMENTS,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DownChanges"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DOWNCHANGES,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DownComments"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DOWNCOMMENTS,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["MA"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS MA,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["errors"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS ERRORS,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["CEID_Definitions"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS CEID_DEFINITIONS,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["TALLI"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS TALLI
	FROM {{ source("ADS", "MADATA_SILVER_CONTROLSPS") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('ADS', 'MADATA_SILVER_CONTROLSPS') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		WW,
		COMMENTS,
		DOWNCHANGES,
		DOWNCOMMENTS,
		MA,
		ERRORS,
		CEID_DEFINITIONS,
		TALLI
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
		CAST(COMMENTS AS TIMESTAMP_NTZ) AS COMMENTS,
		CAST(DOWNCHANGES AS TIMESTAMP_NTZ) AS DOWNCHANGES,
		CAST(DOWNCOMMENTS AS TIMESTAMP_NTZ) AS DOWNCOMMENTS,
		CAST(MA AS TIMESTAMP_NTZ) AS MA,
		CAST(ERRORS AS TIMESTAMP_NTZ) AS ERRORS,
		CAST(CEID_DEFINITIONS AS TIMESTAMP_NTZ) AS CEID_DEFINITIONS,
		CAST(TALLI AS TIMESTAMP_NTZ) AS TALLI
	FROM transform_data
)

SELECT * FROM type_data