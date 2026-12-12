{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_ATTACHMENTS'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["ClientFile"]', 'STRING') AS ClientFile,
	try_variant_get(JSONFIELD, '$["MimeType"]', 'STRING') AS MimeType,
	try_variant_get(JSONFIELD, '$["ServerFile"]', 'STRING') AS ServerFile,
	try_variant_get(JSONFIELD, '$["FileSize"]', 'NUMBER(38,0)') AS FileSize,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["CreatedAt"]', 'STRING'),'/Date()/')) AS CreatedAt,
	try_variant_get(JSONFIELD, '$["CreatedBy"]', 'STRING') AS CreatedBy,
	try_variant_get(JSONFIELD, '$["CreatedByName"]', 'STRING') AS CreatedByName,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'Attachments') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'Attachments') }})
    )
    ,transform_data as
    (
    SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	_FILEDATE
,	_FILENAME
,	ID
,	ClientFile
,	MimeType
,	ServerFile
,	FileSize
,	CreatedAt
,	CreatedBy
,	CreatedByName
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	ID
,	ClientFile
,	MimeType
,	ServerFile
,	FileSize
,	CreatedAt
,	CreatedBy
,	CreatedByName
 from transform_data 
)
SELECT * from type_data