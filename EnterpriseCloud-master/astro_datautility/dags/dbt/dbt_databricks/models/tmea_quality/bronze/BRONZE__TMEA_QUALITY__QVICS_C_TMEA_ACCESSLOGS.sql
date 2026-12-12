{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_ACCESSLOGS'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["AccessedAt"]', 'STRING'),'/Date()/')) AS AccessedAt,
	try_variant_get(JSONFIELD, '$["AccessedBy"]', 'STRING') AS AccessedBy,
	try_variant_get(JSONFIELD, '$["AccessedByName"]', 'STRING') AS AccessedByName,
	try_variant_get(JSONFIELD, '$["AccessedFrom"]', 'STRING') AS AccessedFrom,
	try_variant_get(JSONFIELD, '$["Controller"]', 'STRING') AS Controller,
	try_variant_get(JSONFIELD, '$["Action"]', 'STRING') AS Action,
	try_variant_get(JSONFIELD, '$["ActionKey"]', 'STRING') AS ActionKey,
	try_variant_get(JSONFIELD, '$["Params"]', 'STRING') AS Params,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'AccessLogs') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'AccessLogs') }})
    )
    ,transform_data as
    (
    SELECT
	_FILEDATE
,	_FILENAME
,	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	ID
,	AccessedAt
,	AccessedBy
,	AccessedByName
,	AccessedFrom
,	Controller
,	Action
,	ActionKey
,	Params
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	ID
,	AccessedAt
,	AccessedBy
,	AccessedByName
,	AccessedFrom
,	Controller
,	Action
,	ActionKey
,	Params
 from transform_data 
)
SELECT * from type_data