{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_CURRENTSTATUSES'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["QVICSID"]', 'NUMBER(38,0)') AS QVICSID,
	try_variant_get(JSONFIELD, '$["CategoryID"]', 'NUMBER(38,0)') AS CategoryID,
	try_variant_get(JSONFIELD, '$["Comment"]', 'STRING') AS Comment,
	try_variant_get(JSONFIELD, '$["Comment_Notag"]', 'STRING') AS Comment_Notag,
	try_variant_get(JSONFIELD, '$["CreatedBy"]', 'STRING') AS CreatedBy,
	try_variant_get(JSONFIELD, '$["CreatedByName"]', 'STRING') AS CreatedByName,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["CreatedAt"]', 'STRING'),'/Date()/')) AS CreatedAt,
	try_variant_get(JSONFIELD, '$["UpdatedBy"]', 'STRING') AS UpdatedBy,
	try_variant_get(JSONFIELD, '$["UpdatedByName"]', 'STRING') AS UpdatedByName,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["UpdatedAt"]', 'STRING'),'/Date()/')) AS UpdatedAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["DeletedAt"]', 'STRING'),'/Date()/')) AS DeletedAt,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'CurrentStatuses') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'CurrentStatuses') }})
    )
    ,transform_data as
    (
    SELECT
	_FILEDATE
,	_FILENAME
,	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	ID
,	QVICSID
,	CategoryID
,	Comment
,	Comment_Notag
,	CreatedBy
,	CreatedByName
,	CreatedAt
,	UpdatedBy
,	UpdatedByName
,	UpdatedAt
,	DeletedAt
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	ID
,	QVICSID
,	CategoryID
,	Comment
,	Comment_Notag
,	CreatedBy
,	CreatedByName
,	CreatedAt
,	UpdatedBy
,	UpdatedByName
,	UpdatedAt
,	DeletedAt
 from transform_data 
)
SELECT * from type_data