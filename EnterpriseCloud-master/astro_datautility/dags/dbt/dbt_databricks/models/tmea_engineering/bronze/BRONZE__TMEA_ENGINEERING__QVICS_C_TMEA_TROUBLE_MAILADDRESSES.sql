{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_TROUBLE_MAILADDRESSES'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["BUID"]', 'NUMBER(38,0)') AS BUID,
	try_variant_get(JSONFIELD, '$["TroubleInput"]', 'STRING') AS TroubleInput,
	try_variant_get(JSONFIELD, '$["FirstActionContact"]', 'STRING') AS FirstActionContact,
	try_variant_get(JSONFIELD, '$["TroubleImportantClaimInput"]', 'STRING') AS TroubleImportantClaimInput,
	try_variant_get(JSONFIELD, '$["ClaimSurveyAssigned"]', 'STRING') AS ClaimSurveyAssigned,
	try_variant_get(JSONFIELD, '$["ParmanentCompletion"]', 'STRING') AS ParmanentCompletion,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'Trouble_MailAddresses') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'Trouble_MailAddresses') }})
    )
    ,transform_data as
    (
    SELECT
	_FILEDATE
,	_FILENAME
,	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	ID
,	BUID
,	TroubleInput
,	FirstActionContact
,	TroubleImportantClaimInput
,	ClaimSurveyAssigned
,	ParmanentCompletion
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	ID
,	BUID
,	TroubleInput
,	FirstActionContact
,	TroubleImportantClaimInput
,	ClaimSurveyAssigned
,	ParmanentCompletion
 from transform_data 
)
SELECT * from type_data