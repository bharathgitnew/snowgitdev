/************
Model file generated from Python utility
*************/

{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='QVICS_NEW_V_LISTMESSAGES',
	transient=false,
	tags=["QVICS"]
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ApplicationID"]', 'NUMBER(38,10)') AS APPLICATIONID,
		try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,10)') AS ID,
		try_variant_get(JSONFIELD, '$["QVICSID"]', 'NUMBER(38,10)') AS QVICSID,
		try_variant_get(JSONFIELD, '$["ParentID"]', 'NUMBER(38,10)') AS PARENTID,
		try_variant_get(JSONFIELD, '$["ReplyLevel"]', 'NUMBER(38,10)') AS REPLYLEVEL,
		try_variant_get(JSONFIELD, '$["Author"]', 'STRING') AS AUTHOR,
		try_variant_get(JSONFIELD, '$["AuthorName"]', 'STRING') AS AUTHORNAME,
		try_variant_get(JSONFIELD, '$["Subject"]', 'STRING') AS SUBJECT,
		try_variant_get(JSONFIELD, '$["Message"]', 'STRING') AS MESSAGE,
		try_variant_get(JSONFIELD, '$["Message_Notag"]', 'STRING') AS MESSAGE_NOTAG,
		try_variant_get(JSONFIELD, '$["MessageCategory"]', 'NUMBER(38,10)') AS MESSAGECATEGORY,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["ReplyDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS REPLYDATE,
		try_variant_get(JSONFIELD, '$["ToName"]', 'STRING') AS TONAME,
		try_variant_get(JSONFIELD, '$["ccName"]', 'STRING') AS CCNAME,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["CreatedAt"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS CREATEDAT,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["UpdatedAt"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS UPDATEDAT,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DeletedAt"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS DELETEDAT
	FROM {{ source("QVICS", "V_LISTMESSAGES") }}
WHERE
	_FILEDATE = (SELECT MAX(RUN_TIME) FROM {{ source('QVICS', 'CONTROLTABLE') }} WHERE TABLE_NAME ilike 'V_LISTMESSAGES' ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		APPLICATIONID,
		ID,
		QVICSID,
		PARENTID,
		REPLYLEVEL,
		AUTHOR,
		AUTHORNAME,
		SUBJECT,
		LEFT(MESSAGE, 16000000) AS MESSAGE,
		MESSAGE_NOTAG,
		MESSAGECATEGORY,
		REPLYDATE,
		TONAME,
		CCNAME,
		CREATEDAT,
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
		CAST(APPLICATIONID AS NUMBER(38,10)) AS APPLICATIONID,
		CAST(ID AS NUMBER(38,10)) AS ID,
		CAST(QVICSID AS NUMBER(38,10)) AS QVICSID,
		CAST(PARENTID AS NUMBER(38,10)) AS PARENTID,
		CAST(REPLYLEVEL AS NUMBER(38,10)) AS REPLYLEVEL,
		AUTHOR,
		AUTHORNAME,
		SUBJECT,
		MESSAGE,
		MESSAGE_NOTAG,
		CAST(MESSAGECATEGORY AS NUMBER(38,10)) AS MESSAGECATEGORY,
		CAST(REPLYDATE AS TIMESTAMP_NTZ) AS REPLYDATE,
		TONAME,
		CCNAME,
		CAST(CREATEDAT AS TIMESTAMP_NTZ) AS CREATEDAT,
		CAST(UPDATEDAT AS TIMESTAMP_NTZ) AS UPDATEDAT,
		CAST(DELETEDAT AS TIMESTAMP_NTZ) AS DELETEDAT
	FROM transform_data
)

SELECT * FROM type_data