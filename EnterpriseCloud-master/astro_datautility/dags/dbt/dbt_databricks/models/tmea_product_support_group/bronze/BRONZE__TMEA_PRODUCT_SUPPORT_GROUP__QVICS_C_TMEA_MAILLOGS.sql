{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_MAILLOGS'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["Operator"]', 'STRING') AS Operator,
	try_variant_get(JSONFIELD, '$["OperatorName"]', 'STRING') AS OperatorName,
	try_variant_get(JSONFIELD, '$["TOAddress"]', 'STRING') AS TOAddress,
	try_variant_get(JSONFIELD, '$["CCAddress"]', 'STRING') AS CCAddress,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["SentAt"]', 'STRING'),'/Date()/')) AS SentAt,
	try_variant_get(JSONFIELD, '$["Subject"]', 'STRING') AS Subject,
	try_variant_get(JSONFIELD, '$["error"]', 'STRING') AS error,
	try_variant_get(JSONFIELD, '$["isReminder"]', 'STRING') AS isReminder,
	try_variant_get(JSONFIELD, '$["modelName"]', 'STRING') AS modelName,
	try_variant_get(JSONFIELD, '$["modelKey"]', 'NUMBER(38,0)') AS modelKey,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'MailLogs') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'MailLogs') }})
    )
    ,transform_data as
    (
    SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	_FILEDATE
,	_FILENAME
,	ID
,	Operator
,	OperatorName
,	TOAddress
,	CCAddress
,	SentAt
,	Subject
,	error
,	isReminder
,	modelName
,	modelKey
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	ID
,	Operator
,	OperatorName
,	TOAddress
,	CCAddress
,	SentAt
,	Subject
,	error
,	isReminder
,	modelName
,	modelKey
 from transform_data 
)
SELECT * from type_data