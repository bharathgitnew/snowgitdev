{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_TROUBLE_OWNERS'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,0)') AS id,
	try_variant_get(JSONFIELD, '$["troubleID"]', 'NUMBER(38,0)') AS troubleID,
	try_variant_get(JSONFIELD, '$["owner"]', 'STRING') AS owner,
	try_variant_get(JSONFIELD, '$["ownerName"]', 'STRING') AS ownerName,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'Trouble_Owners') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'Trouble_Owners') }})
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
,	owner
,	ownerName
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
,	owner
,	ownerName
 from transform_data 
)
SELECT * from type_data