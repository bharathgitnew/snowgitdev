{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_PARMANENTMEASURES'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["TroubleID"]', 'NUMBER(38,0)') AS TroubleID,
	try_variant_get(JSONFIELD, '$["Subject"]', 'STRING') AS Subject,
	try_variant_get(JSONFIELD, '$["Measures_J"]', 'STRING') AS Measures_J,
	try_variant_get(JSONFIELD, '$["Measures_J_Notag"]', 'STRING') AS Measures_J_Notag,
	try_variant_get(JSONFIELD, '$["Measures_E"]', 'STRING') AS Measures_E,
	try_variant_get(JSONFIELD, '$["Measures_E_Notag"]', 'STRING') AS Measures_E_Notag,
	try_variant_get(JSONFIELD, '$["Cause_J"]', 'STRING') AS Cause_J,
	try_variant_get(JSONFIELD, '$["Cause_J_Notag"]', 'STRING') AS Cause_J_Notag,
	try_variant_get(JSONFIELD, '$["Cause_E"]', 'STRING') AS Cause_E,
	try_variant_get(JSONFIELD, '$["Cause_E_Notag"]', 'STRING') AS Cause_E_Notag,
	try_variant_get(JSONFIELD, '$["Spread_J"]', 'STRING') AS Spread_J,
	try_variant_get(JSONFIELD, '$["Spread_J_Notag"]', 'STRING') AS Spread_J_Notag,
	try_variant_get(JSONFIELD, '$["Spread_E"]', 'STRING') AS Spread_E,
	try_variant_get(JSONFIELD, '$["Spread_E_Notag"]', 'STRING') AS Spread_E_Notag,
	try_variant_get(JSONFIELD, '$["IsDesignChanged"]', 'STRING') AS IsDesignChanged,
	try_variant_get(JSONFIELD, '$["ECENo"]', 'STRING') AS ECENo,
	try_variant_get(JSONFIELD, '$["JobNo"]', 'STRING') AS JobNo,
	try_variant_get(JSONFIELD, '$["ECANo"]', 'STRING') AS ECANo,
	try_variant_get(JSONFIELD, '$["FCNNo"]', 'STRING') AS FCNNo,
	try_variant_get(JSONFIELD, '$["Comments"]', 'STRING') AS Comments,
	try_variant_get(JSONFIELD, '$["Comments_Notag"]', 'STRING') AS Comments_Notag,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["CreatedAt"]', 'STRING'),'/Date()/')) AS CreatedAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["UpdatedAt"]', 'STRING'),'/Date()/')) AS UpdatedAt,
	try_variant_get(JSONFIELD, '$["IsECAIssued"]', 'STRING') AS IsECAIssued,
	try_variant_get(JSONFIELD, '$["ECPNo"]', 'STRING') AS ECPNo,
	try_variant_get(JSONFIELD, '$["operatedTicketNo"]', 'STRING') AS operatedTicketNo,
	try_variant_get(JSONFIELD, '$["operatedTicketNo1"]', 'STRING') AS operatedTicketNo1,
	try_variant_get(JSONFIELD, '$["operatedTicketNo2"]', 'STRING') AS operatedTicketNo2,
	try_variant_get(JSONFIELD, '$["operatedTicketNo3"]', 'STRING') AS operatedTicketNo3,
	try_variant_get(JSONFIELD, '$["releaseInfo"]', 'STRING') AS releaseInfo,
	try_variant_get(JSONFIELD, '$["releaseInfo_Notag"]', 'STRING') AS releaseInfo_Notag,
	try_variant_get(JSONFIELD, '$["releaseVersion"]', 'STRING') AS releaseVersion,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["releaseDate"]', 'STRING'),'/Date()/')) AS releaseDate,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'ParmanentMeasures') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'ParmanentMeasures') }})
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
,	Subject
,	Measures_J
,	Measures_J_Notag
,	Measures_E
,	Measures_E_Notag
,	Cause_J
,	Cause_J_Notag
,	Cause_E
,	Cause_E_Notag
,	Spread_J
,	Spread_J_Notag
,	Spread_E
,	Spread_E_Notag
,	IsDesignChanged
,	ECENo
,	JobNo
,	ECANo
,	FCNNo
,	Comments
,	Comments_Notag
,	CreatedAt
,	UpdatedAt
,	IsECAIssued
,	ECPNo
,	operatedTicketNo
,	operatedTicketNo1
,	operatedTicketNo2
,	operatedTicketNo3
,	releaseInfo
,	releaseInfo_Notag
,	releaseVersion
,	releaseDate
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
,	Subject
,	Measures_J
,	Measures_J_Notag
,	Measures_E
,	Measures_E_Notag
,	Cause_J
,	Cause_J_Notag
,	Cause_E
,	Cause_E_Notag
,	Spread_J
,	Spread_J_Notag
,	Spread_E
,	Spread_E_Notag
,	IsDesignChanged
,	ECENo
,	JobNo
,	ECANo
,	FCNNo
,	Comments
,	Comments_Notag
,	CreatedAt
,	UpdatedAt
,	IsECAIssued
,	ECPNo
,	operatedTicketNo
,	operatedTicketNo1
,	operatedTicketNo2
,	operatedTicketNo3
,	releaseInfo
,	releaseInfo_Notag
,	releaseVersion
,	releaseDate
 from transform_data 
)
SELECT * from type_data