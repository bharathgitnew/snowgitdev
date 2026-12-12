{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_ApprovalActivities'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["TroubleID"]', 'NUMBER(38,0)') AS TroubleID,
	try_variant_get(JSONFIELD, '$["Sequence"]', 'NUMBER(38,0)') AS Sequence,
	try_variant_get(JSONFIELD, '$["ApprovalName_J"]', 'STRING') AS ApprovalName_J,
	try_variant_get(JSONFIELD, '$["ApprovalName_E"]', 'STRING') AS ApprovalName_E,
	try_variant_get(JSONFIELD, '$["ApprovalCategory"]', 'NUMBER(38,0)') AS ApprovalCategory,
	try_variant_get(JSONFIELD, '$["Approver"]', 'STRING') AS Approver,
	try_variant_get(JSONFIELD, '$["ApproverName"]', 'STRING') AS ApproverName,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["ApprovedAt"]', 'STRING'),'/Date()/')) AS ApprovedAt,
	try_variant_get(JSONFIELD, '$["LabelName_J"]', 'STRING') AS LabelName_J,
	try_variant_get(JSONFIELD, '$["LabelName_E"]', 'STRING') AS LabelName_E,
	try_variant_get(JSONFIELD, '$["IsCurrent"]', 'STRING') AS IsCurrent,
	try_variant_get(JSONFIELD, '$["NextID"]', 'NUMBER(38,0)') AS NextID,
	try_variant_get(JSONFIELD, '$["IsSkippable"]', 'STRING') AS IsSkippable,
	try_variant_get(JSONFIELD, '$["IsSkipped"]', 'STRING') AS IsSkipped,
	try_variant_get(JSONFIELD, '$["VerifierID"]', 'NUMBER(38,0)') AS VerifierID,
	try_variant_get(JSONFIELD, '$["VerifyCategory_J"]', 'STRING') AS VerifyCategory_J,
	try_variant_get(JSONFIELD, '$["VerifyCategory_E"]', 'STRING') AS VerifyCategory_E,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'ApprovalActivities') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'ApprovalActivities') }})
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
,	Sequence
,	ApprovalName_J
,	ApprovalName_E
,	ApprovalCategory
,	Approver
,	ApproverName
,	ApprovedAt
,	LabelName_J
,	LabelName_E
,	IsCurrent
,	NextID
,	IsSkippable
,	IsSkipped
,	VerifierID
,	VerifyCategory_J
,	VerifyCategory_E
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
,	Sequence
,	ApprovalName_J
,	ApprovalName_E
,	ApprovalCategory
,	Approver
,	ApproverName
,	ApprovedAt
,	LabelName_J
,	LabelName_E
,	IsCurrent
,	NextID
,	IsSkippable
,	IsSkipped
,	VerifierID
,	VerifyCategory_J
,	VerifyCategory_E
 from transform_data 
)
SELECT * from type_data