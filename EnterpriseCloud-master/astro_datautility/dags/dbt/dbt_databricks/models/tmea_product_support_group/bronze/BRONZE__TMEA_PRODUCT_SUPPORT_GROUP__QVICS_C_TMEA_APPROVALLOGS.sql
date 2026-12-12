{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_APPROVALLOGS'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["ApprovalActivityID"]', 'NUMBER(38,0)') AS ApprovalActivityID,
	try_variant_get(JSONFIELD, '$["Operator"]', 'STRING') AS Operator,
	try_variant_get(JSONFIELD, '$["OperatorName"]', 'STRING') AS OperatorName,
	try_variant_get(JSONFIELD, '$["Action_J"]', 'STRING') AS Action_J,
	try_variant_get(JSONFIELD, '$["Action_E"]', 'STRING') AS Action_E,
	try_variant_get(JSONFIELD, '$["Comment"]', 'STRING') AS Comment,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["OperatedAt"]', 'STRING'),'/Date()/')) AS OperatedAt,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'ApprovalLogs') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'ApprovalLogs') }})
    )
    ,transform_data as
    (
    SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	_FILEDATE
,	_FILENAME
,	ID
,	ApprovalActivityID
,	Operator
,	OperatorName
,	Action_J
,	Action_E
,	Comment
,	OperatedAt
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	ID
,	ApprovalActivityID
,	Operator
,	OperatorName
,	Action_J
,	Action_E
,	Comment
,	OperatedAt
 from transform_data 
)
SELECT * from type_data