/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='QVICS_NEW_V_LISTCURRENTSTATUSES',
	transient=false,
	tags=["QVICS"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["QVICSID"]', 'NUMBER(38,10)') AS QVICSID,
		try_variant_get(JSONFIELD, '$["QVICS_No"]', 'NUMBER(38,10)') AS QVICS_NO,
		try_variant_get(JSONFIELD, '$["ApplicationID"]', 'NUMBER(38,10)') AS APPLICATIONID,
		try_variant_get(JSONFIELD, '$["CategoryID"]', 'NUMBER(38,10)') AS CATEGORYID,
		try_variant_get(JSONFIELD, '$["Comment_Notag"]', 'STRING') AS COMMENT_NOTAG,
		try_variant_get(JSONFIELD, '$["CreatedBy"]', 'STRING') AS CREATEDBY,
		try_variant_get(JSONFIELD, '$["CreatedByName"]', 'STRING') AS CREATEDBYNAME,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["CreatedAt"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS CREATEDAT,
		try_variant_get(JSONFIELD, '$["UpdatedBy"]', 'STRING') AS UPDATEDBY,
		try_variant_get(JSONFIELD, '$["UpdatedByName"]', 'STRING') AS UPDATEDBYNAME,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["UpdatedAt"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS UPDATEDAT,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DeletedAt"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DELETEDAT
	FROM {{ source("QVICS", "V_LISTCURRENTSTATUSES") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('QVICS', 'CONTROLTABLE') }} WHERE TABLE_NAME ilike 'V_LISTCURRENTSTATUSES' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		ID,
		QVICSID,
		QVICS_NO,
		APPLICATIONID,
		CATEGORYID,
		COMMENT_NOTAG,
		CREATEDBY,
		CREATEDBYNAME,
		CREATEDAT,
		UPDATEDBY,
		UPDATEDBYNAME,
		UPDATEDAT,
		DELETEDAT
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
		CAST(QVICSID AS NUMBER(38,10)) AS QVICSID,
		CAST(QVICS_NO AS NUMBER(38,10)) AS QVICS_NO,
		CAST(APPLICATIONID AS NUMBER(38,10)) AS APPLICATIONID,
		CAST(CATEGORYID AS NUMBER(38,10)) AS CATEGORYID,
		COMMENT_NOTAG,
		CREATEDBY,
		CREATEDBYNAME,
		CAST(CREATEDAT AS TIMESTAMP_NTZ) AS CREATEDAT,
		UPDATEDBY,
		UPDATEDBYNAME,
		CAST(UPDATEDAT AS TIMESTAMP_NTZ) AS UPDATEDAT,
		CAST(DELETEDAT AS TIMESTAMP_NTZ) AS DELETEDAT
	FROM transform_data
)

SELECT * FROM type_data