{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_MYWATCHES'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,0)') AS id,
	try_variant_get(JSONFIELD, '$["qvicsID"]', 'NUMBER(38,0)') AS qvicsID,
	try_variant_get(JSONFIELD, '$["account"]', 'STRING') AS account,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["createdAt"]', 'STRING'),'/Date()/')) AS createdAt,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'MyWatches') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'MyWatches') }})
    )
    ,transform_data as
    (
    SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	_FILEDATE
,	_FILENAME
,	id
,	qvicsID
,	account
,	createdAt
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	id
,	qvicsID
,	account
,	createdAt
 from transform_data 
)
SELECT * from type_data