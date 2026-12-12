{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_EMERGENTMEASURE_ATTACHMENTS'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["id"]', 'NUMBER(38,0)') AS id,
	try_variant_get(JSONFIELD, '$["AttachmentID"]', 'NUMBER(38,0)') AS AttachmentID,
	try_variant_get(JSONFIELD, '$["EmergentMeasureID"]', 'NUMBER(38,0)') AS EmergentMeasureID,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'EmergentMeasure_Attachments') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'EmergentMeasure_Attachments') }})
    )
    ,transform_data as
    (
    SELECT
	_FILEDATE
,	_FILENAME
,	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	id
,	AttachmentID
,	EmergentMeasureID
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	id
,	AttachmentID
,	EmergentMeasureID
 from transform_data 
)
SELECT * from type_data