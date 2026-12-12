{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_EmergentMeasures'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["TroubleID"]', 'NUMBER(38,0)') AS TroubleID,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["causeIdentificationDate"]', 'STRING'),'/Date()/')) AS causeIdentificationDate,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["ExecutionDate"]', 'STRING'),'/Date()/')) AS ExecutionDate,
	try_variant_get(JSONFIELD, '$["Measures"]', 'STRING') AS Measures,
	try_variant_get(JSONFIELD, '$["Measures_Notag"]', 'STRING') AS Measures_Notag,
	try_variant_get(JSONFIELD, '$["rootCause"]', 'STRING') AS rootCause,
	try_variant_get(JSONFIELD, '$["rootCause_Notag"]', 'STRING') AS rootCause_Notag,
	try_variant_get(JSONFIELD, '$["counterMeasure"]', 'STRING') AS counterMeasure,
	try_variant_get(JSONFIELD, '$["counterMeasure_Notag"]', 'STRING') AS counterMeasure_Notag,
	try_variant_get(JSONFIELD, '$["ClaimSurveyDemandID"]', 'NUMBER(38,0)') AS ClaimSurveyDemandID,
	try_variant_get(JSONFIELD, '$["InformationDevelopmentID"]', 'NUMBER(38,0)') AS InformationDevelopmentID,
	try_variant_get(JSONFIELD, '$["ClaimFromCustomer"]', 'STRING') AS ClaimFromCustomer,
	try_variant_get(JSONFIELD, '$["ClaimFromCustomer_Notag"]', 'STRING') AS ClaimFromCustomer_Notag,
	try_variant_get(JSONFIELD, '$["IsReportNecessity"]', 'STRING') AS IsReportNecessity,
	try_variant_get(JSONFIELD, '$["IsNeedDesiredDeadline"]', 'STRING') AS IsNeedDesiredDeadline,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["DesiredDeliveryDate"]', 'STRING'),'/Date()/')) AS DesiredDeliveryDate,
	try_variant_get(JSONFIELD, '$["AnswerLanguage"]', 'STRING') AS AnswerLanguage,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["CreatedAt"]', 'STRING'),'/Date()/')) AS CreatedAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["UpdatedAt"]', 'STRING'),'/Date()/')) AS UpdatedAt,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'EmergentMeasures') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'EmergentMeasures') }})
    )
    ,transform_data as
    (
    SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	_FILEDATE
,	_FILENAME
,	ID
,	TroubleID
,	causeIdentificationDate
,	ExecutionDate
,	Measures
,	Measures_Notag
,	rootCause
,	rootCause_Notag
,	counterMeasure
,	counterMeasure_Notag
,	ClaimSurveyDemandID
,	InformationDevelopmentID
,	ClaimFromCustomer
,	ClaimFromCustomer_Notag
,	IsReportNecessity
,	IsNeedDesiredDeadline
,	DesiredDeliveryDate
,	AnswerLanguage
,	CreatedAt
,	UpdatedAt
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	ID
,	TroubleID
,	causeIdentificationDate
,	ExecutionDate
,	Measures
,	Measures_Notag
,	rootCause
,	rootCause_Notag
,	counterMeasure
,	counterMeasure_Notag
,	ClaimSurveyDemandID
,	InformationDevelopmentID
,	ClaimFromCustomer
,	ClaimFromCustomer_Notag
,	IsReportNecessity
,	IsNeedDesiredDeadline
,	DesiredDeliveryDate
,	AnswerLanguage
,	CreatedAt
,	UpdatedAt
 from transform_data 
)
SELECT * from type_data