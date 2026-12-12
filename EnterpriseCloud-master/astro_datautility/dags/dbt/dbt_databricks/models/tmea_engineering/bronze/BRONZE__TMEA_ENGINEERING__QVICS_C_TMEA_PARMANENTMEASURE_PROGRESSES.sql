{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_PARMANENTMEASURE_PROGRESSES'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["TroubleID"]', 'NUMBER(38,0)') AS TroubleID,
	try_variant_get(JSONFIELD, '$["ProgressID"]', 'NUMBER(38,0)') AS ProgressID,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["registeredAt"]', 'STRING'),'/Date()/')) AS registeredAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["processDeadLine"]', 'STRING'),'/Date()/')) AS processDeadLine,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["processedAt"]', 'STRING'),'/Date()/')) AS processedAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["processDueDate"]', 'STRING'),'/Date()/')) AS processDueDate,
	try_variant_get(JSONFIELD, '$["processedBy"]', 'STRING') AS processedBy,
	try_variant_get(JSONFIELD, '$["processedByName"]', 'STRING') AS processedByName,
	try_variant_get(JSONFIELD, '$["instructBy"]', 'STRING') AS instructBy,
	try_variant_get(JSONFIELD, '$["instructByName"]', 'STRING') AS instructByName,
	try_variant_get(JSONFIELD, '$["IsEnd"]', 'STRING') AS IsEnd,
	try_variant_get(JSONFIELD, '$["JobNo"]', 'STRING') AS JobNo,
	try_variant_get(JSONFIELD, '$["Notes"]', 'STRING') AS Notes,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'ParmanentMeasure_Progresses') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'ParmanentMeasure_Progresses') }})
    )
    ,transform_data as
    (
    SELECT
	_FILEDATE
,	_FILENAME
,	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	ID
,	TroubleID
,	ProgressID
,	registeredAt
,	processDeadLine
,	processedAt
,	processDueDate
,	processedBy
,	processedByName
,	instructBy
,	instructByName
,	IsEnd
,	JobNo
,	Notes
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	ID
,	TroubleID
,	ProgressID
,	registeredAt
,	processDeadLine
,	processedAt
,	processDueDate
,	processedBy
,	processedByName
,	instructBy
,	instructByName
,	IsEnd
,	JobNo
,	Notes
 from transform_data 
)
SELECT * from type_data