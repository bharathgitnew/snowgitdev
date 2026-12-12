{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_TROUBLE_LOCKS'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,0)') AS id,
	try_variant_get(JSONFIELD, '$["troubleID"]', 'NUMBER(38,0)') AS troubleID,
	try_variant_get(JSONFIELD, '$["lockedBy"]', 'STRING') AS lockedBy,
	try_variant_get(JSONFIELD, '$["lockedByName"]', 'STRING') AS lockedByName,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["lockedAt"]', 'STRING'),'/Date()/')) AS lockedAt,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'Trouble_Locks') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'Trouble_Locks') }})
    )
    ,transform_data as
    (
    SELECT
	_FILEDATE
,	_FILENAME
,	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	id
,	troubleID
,	lockedBy
,	lockedByName
,	lockedAt
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	id
,	troubleID
,	lockedBy
,	lockedByName
,	lockedAt
 from transform_data 
)
SELECT * from type_data