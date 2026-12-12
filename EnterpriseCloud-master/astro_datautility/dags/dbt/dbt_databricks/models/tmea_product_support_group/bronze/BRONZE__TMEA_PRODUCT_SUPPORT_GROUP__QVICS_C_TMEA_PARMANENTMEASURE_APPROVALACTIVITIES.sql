{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_PARMANENTMEASURE_APPROVALACTIVITIES'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["ApprovalID"]', 'NUMBER(38,0)') AS ApprovalID,
	try_variant_get(JSONFIELD, '$["ParmanentMeasureID"]', 'NUMBER(38,0)') AS ParmanentMeasureID,
	try_variant_get(JSONFIELD, '$["TroubleID"]', 'NUMBER(38,0)') AS TroubleID,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'ParmanentMeasure_ApprovalActivities') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'ParmanentMeasure_ApprovalActivities') }})
    )
    ,transform_data as
    (
    SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	_FILEDATE
,	_FILENAME
,	ID
,	ApprovalID
,	ParmanentMeasureID
,	TroubleID
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	ID
,	ApprovalID
,	ParmanentMeasureID
,	TroubleID
 from transform_data 
)
SELECT * from type_data