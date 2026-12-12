{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_CLAIMSURVEYS'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["TroubleID"]', 'NUMBER(38,0)') AS TroubleID,
	try_variant_get(JSONFIELD, '$["ManageNo"]', 'STRING') AS ManageNo,
	try_variant_get(JSONFIELD, '$["IsImportantClaim"]', 'STRING') AS IsImportantClaim,
	try_variant_get(JSONFIELD, '$["JudgeID"]', 'NUMBER(38,0)') AS JudgeID,
	try_variant_get(JSONFIELD, '$["Judge"]', 'STRING') AS Judge,
	try_variant_get(JSONFIELD, '$["JudgeName"]', 'STRING') AS JudgeName,
	try_variant_get(JSONFIELD, '$["JudgmentReason"]', 'STRING') AS JudgmentReason,
	try_variant_get(JSONFIELD, '$["JudgmentReason_Notag"]', 'STRING') AS JudgmentReason_Notag,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["JudgedAt"]', 'STRING'),'/Date()/')) AS JudgedAt,
	try_variant_get(JSONFIELD, '$["M_ClaimSurveyFactorID"]', 'NUMBER(38,0)') AS M_ClaimSurveyFactorID,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'ClaimSurveys') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'ClaimSurveys') }})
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
,	ManageNo
,	IsImportantClaim
,	JudgeID
,	Judge
,	JudgeName
,	JudgmentReason
,	JudgmentReason_Notag
,	JudgedAt
,	M_ClaimSurveyFactorID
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
,	ManageNo
,	IsImportantClaim
,	JudgeID
,	Judge
,	JudgeName
,	JudgmentReason
,	JudgmentReason_Notag
,	JudgedAt
,	M_ClaimSurveyFactorID
 from transform_data 
)
SELECT * from type_data