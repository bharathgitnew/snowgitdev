{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_MESSAGES'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["QVICSID"]', 'NUMBER(38,0)') AS QVICSID,
	try_variant_get(JSONFIELD, '$["ParentID"]', 'NUMBER(38,0)') AS ParentID,
	try_variant_get(JSONFIELD, '$["ReplyLevel"]', 'NUMBER(38,0)') AS ReplyLevel,
	try_variant_get(JSONFIELD, '$["Author"]', 'STRING') AS Author,
	try_variant_get(JSONFIELD, '$["AuthorName"]', 'STRING') AS AuthorName,
	try_variant_get(JSONFIELD, '$["Subject"]', 'STRING') AS Subject,
	try_variant_get(JSONFIELD, '$["Message"]', 'STRING') AS Message,
	try_variant_get(JSONFIELD, '$["Message_Notag"]', 'STRING') AS Message_Notag,
	try_variant_get(JSONFIELD, '$["MessageCategory"]', 'NUMBER(38,0)') AS MessageCategory,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["ReplyDate"]', 'STRING'),'/Date()/')) AS ReplyDate,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["CreatedAt"]', 'STRING'),'/Date()/')) AS CreatedAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["UpdatedAt"]', 'STRING'),'/Date()/')) AS UpdatedAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["DeletedAt"]', 'STRING'),'/Date()/')) AS DeletedAt,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'Messages') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'Messages') }})
    )
    ,transform_data as
    (
    SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	_FILEDATE
,	_FILENAME
,	ID
,	QVICSID
,	ParentID
,	ReplyLevel
,	Author
,	AuthorName
,	Subject
,	Message
,	Message_Notag
,	MessageCategory
,	ReplyDate
,	CreatedAt
,	UpdatedAt
,	DeletedAt
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	ID
,	QVICSID
,	ParentID
,	ReplyLevel
,	Author
,	AuthorName
,	Subject
,	Message
,	Message_Notag
,	MessageCategory
,	ReplyDate
,	CreatedAt
,	UpdatedAt
,	DeletedAt
 from transform_data 
)
SELECT * from type_data