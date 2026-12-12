{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_TROUBLES'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["QVICSID"]', 'NUMBER(38,0)') AS QVICSID,
	try_variant_get(JSONFIELD, '$["Subject"]', 'STRING') AS Subject,
	try_variant_get(JSONFIELD, '$["Reporter"]', 'STRING') AS Reporter,
	try_variant_get(JSONFIELD, '$["ReporterName"]', 'STRING') AS ReporterName,
	try_variant_get(JSONFIELD, '$["WTSCOwner"]', 'STRING') AS WTSCOwner,
	try_variant_get(JSONFIELD, '$["WTSCOwnerName"]', 'STRING') AS WTSCOwnerName,
	try_variant_get(JSONFIELD, '$["Phenomena"]', 'STRING') AS Phenomena,
	try_variant_get(JSONFIELD, '$["Phenomena_Notag"]', 'STRING') AS Phenomena_Notag,
	try_variant_get(JSONFIELD, '$["RemarksColumn"]', 'STRING') AS RemarksColumn,
	try_variant_get(JSONFIELD, '$["RemarksColumn_Notag"]', 'STRING') AS RemarksColumn_Notag,
	try_variant_get(JSONFIELD, '$["StatusID"]', 'NUMBER(38,0)') AS StatusID,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["OccurenceDate"]', 'STRING'),'/Date()/')) AS OccurenceDate,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["CompletionDate"]', 'STRING'),'/Date()/')) AS CompletionDate,
	try_variant_get(JSONFIELD, '$["CallID"]', 'STRING') AS CallID,
	try_variant_get(JSONFIELD, '$["InquiryID"]', 'STRING') AS InquiryID,
	try_variant_get(JSONFIELD, '$["BusinessUnitID"]', 'NUMBER(38,0)') AS BusinessUnitID,
	try_variant_get(JSONFIELD, '$["IsEscalationTrouble"]', 'STRING') AS IsEscalationTrouble,
	try_variant_get(JSONFIELD, '$["EscalationTypeID"]', 'NUMBER(38,0)') AS EscalationTypeID,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["PreEscalationInputedAt"]', 'STRING'),'/Date()/')) AS PreEscalationInputedAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["EscalationInputedAt"]', 'STRING'),'/Date()/')) AS EscalationInputedAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["PostEscalationInputedAt"]', 'STRING'),'/Date()/')) AS PostEscalationInputedAt,
	try_variant_get(JSONFIELD, '$["FERequestTypeID"]', 'NUMBER(38,0)') AS FERequestTypeID,
	try_variant_get(JSONFIELD, '$["PriorityReason"]', 'STRING') AS PriorityReason,
	try_variant_get(JSONFIELD, '$["IsCompleteTopPriority"]', 'STRING') AS IsCompleteTopPriority,
	try_variant_get(JSONFIELD, '$["IsTopReport"]', 'STRING') AS IsTopReport,
	try_variant_get(JSONFIELD, '$["IsImportantClaim"]', 'STRING') AS IsImportantClaim,
	try_variant_get(JSONFIELD, '$["CatsCallNo"]', 'STRING') AS CatsCallNo,
	try_variant_get(JSONFIELD, '$["TSRReportNo"]', 'STRING') AS TSRReportNo,
	try_variant_get(JSONFIELD, '$["SafetyVICSNo"]', 'STRING') AS SafetyVICSNo,
	try_variant_get(JSONFIELD, '$["IsSafetyVicsTrouble"]', 'STRING') AS IsSafetyVicsTrouble,
	try_variant_get(JSONFIELD, '$["IsRelatedWithSafetyVICS"]', 'STRING') AS IsRelatedWithSafetyVICS,
	try_variant_get(JSONFIELD, '$["SafetyTIRSNo"]', 'STRING') AS SafetyTIRSNo,
	try_variant_get(JSONFIELD, '$["MachineOperationalStatusID"]', 'NUMBER(38,0)') AS MachineOperationalStatusID,
	try_variant_get(JSONFIELD, '$["AlermCode"]', 'STRING') AS AlermCode,
	try_variant_get(JSONFIELD, '$["LogId"]', 'NUMBER(38,0)') AS LogId,
	try_variant_get(JSONFIELD, '$["LogStorageLocation"]', 'STRING') AS LogStorageLocation,
	try_variant_get(JSONFIELD, '$["DemandFromCustomerID"]', 'NUMBER(38,0)') AS DemandFromCustomerID,
	try_variant_get(JSONFIELD, '$["JobNo"]', 'STRING') AS JobNo,
	try_variant_get(JSONFIELD, '$["SpreadConditionID"]', 'NUMBER(38,0)') AS SpreadConditionID,
	try_variant_get(JSONFIELD, '$["IsPropulsionIssue"]', 'STRING') AS IsPropulsionIssue,
	try_variant_get(JSONFIELD, '$["PropulsionIssueRankID"]', 'NUMBER(38,0)') AS PropulsionIssueRankID,
	try_variant_get(JSONFIELD, '$["CustomerSectionName"]', 'STRING') AS CustomerSectionName,
	try_variant_get(JSONFIELD, '$["CustomerChargeName"]', 'STRING') AS CustomerChargeName,
	try_variant_get(JSONFIELD, '$["CustomerContactAddress"]', 'STRING') AS CustomerContactAddress,
	try_variant_get(JSONFIELD, '$["WaferPieces"]', 'STRING') AS WaferPieces,
	try_variant_get(JSONFIELD, '$["WaferInch"]', 'STRING') AS WaferInch,
	try_variant_get(JSONFIELD, '$["WaferLot"]', 'STRING') AS WaferLot,
	try_variant_get(JSONFIELD, '$["RelatedQVICSIDList"]', 'STRING') AS RelatedQVICSIDList,
	try_variant_get(JSONFIELD, '$["bugOccurrenceVer"]', 'STRING') AS bugOccurrenceVer,
	try_variant_get(JSONFIELD, '$["IsCustomerClaimIssuedNo"]', 'STRING') AS IsCustomerClaimIssuedNo,
	try_variant_get(JSONFIELD, '$["CustomerClaimIssuedNo"]', 'STRING') AS CustomerClaimIssuedNo,
	try_variant_get(JSONFIELD, '$["plateLength"]', 'STRING') AS plateLength,
	try_variant_get(JSONFIELD, '$["plateBreadth"]', 'STRING') AS plateBreadth,
	try_variant_get(JSONFIELD, '$["platePiece"]', 'STRING') AS platePiece,
	try_variant_get(JSONFIELD, '$["operatedTicketNo"]', 'STRING') AS operatedTicketNo,
	try_variant_get(JSONFIELD, '$["operatedTicketNo1"]', 'STRING') AS operatedTicketNo1,
	try_variant_get(JSONFIELD, '$["operatedTicketNo2"]', 'STRING') AS operatedTicketNo2,
	try_variant_get(JSONFIELD, '$["operatedTicketNo3"]', 'STRING') AS operatedTicketNo3,
	try_variant_get(JSONFIELD, '$["releaseInfo"]', 'STRING') AS releaseInfo,
	try_variant_get(JSONFIELD, '$["releaseInfo_Notag"]', 'STRING') AS releaseInfo_Notag,
	try_variant_get(JSONFIELD, '$["releaseVersion"]', 'STRING') AS releaseVersion,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["releaseDate"]', 'STRING'),'/Date()/')) AS releaseDate,
	try_variant_get(JSONFIELD, '$["M_softWareStatusesID"]', 'NUMBER(38,0)') AS M_softWareStatusesID,
	try_variant_get(JSONFIELD, '$["M_softWareClassificationsID"]', 'NUMBER(38,0)') AS M_softWareClassificationsID,
	try_variant_get(JSONFIELD, '$["RedMineIssueNo"]', 'NUMBER(38,0)') AS RedMineIssueNo,
	try_variant_get(JSONFIELD, '$["priorityID"]', 'NUMBER(38,0)') AS priorityID,
	try_variant_get(JSONFIELD, '$["isProcessingInfluence"]', 'STRING') AS isProcessingInfluence,
	try_variant_get(JSONFIELD, '$["M_OperationBeforeTroubleID"]', 'NUMBER(38,0)') AS M_OperationBeforeTroubleID,
	try_variant_get(JSONFIELD, '$["M_StatusOfTroubleMomentID"]', 'NUMBER(38,0)') AS M_StatusOfTroubleMomentID,
	try_variant_get(JSONFIELD, '$["CRMIssueNo"]', 'STRING') AS CRMIssueNo,
	try_variant_get(JSONFIELD, '$["UID"]', 'STRING') AS UID,
	try_variant_get(JSONFIELD, '$["isRelatedWithCRM"]', 'STRING') AS isRelatedWithCRM,
	try_variant_get(JSONFIELD, '$["issuanceMotiveID"]', 'NUMBER(38,0)') AS issuanceMotiveID,
	try_variant_get(JSONFIELD, '$["LocalCorporationID"]', 'NUMBER(38,0)') AS LocalCorporationID,
	try_variant_get(JSONFIELD, '$["STSFID"]', 'NUMBER(38,0)') AS STSFID,
	try_variant_get(JSONFIELD, '$["STSFInputContents"]', 'STRING') AS STSFInputContents,
	try_variant_get(JSONFIELD, '$["STSFInputContents_Notag"]', 'STRING') AS STSFInputContents_Notag,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["CreatedAt"]', 'STRING'),'/Date()/')) AS CreatedAt,
	try_variant_get(JSONFIELD, '$["CreatedBy"]', 'STRING') AS CreatedBy,
	try_variant_get(JSONFIELD, '$["CreatedByName"]', 'STRING') AS CreatedByName,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["UpdatedAt"]', 'STRING'),'/Date()/')) AS UpdatedAt,
	try_variant_get(JSONFIELD, '$["UpdatedBy"]', 'STRING') AS UpdatedBy,
	try_variant_get(JSONFIELD, '$["UpdatedByName"]', 'STRING') AS UpdatedByName,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["DeletedAt"]', 'STRING'),'/Date()/')) AS DeletedAt,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'Troubles') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'Troubles') }})
    )
    ,transform_data as
    (
    SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	_FILEDATE
,	_FILENAME
,	ID
,	QVICSID
,	Subject
,	Reporter
,	ReporterName
,	WTSCOwner
,	WTSCOwnerName
,	Phenomena
,	Phenomena_Notag
,	RemarksColumn
,	RemarksColumn_Notag
,	StatusID
,	OccurenceDate
,	CompletionDate
,	CallID
,	InquiryID
,	BusinessUnitID
,	IsEscalationTrouble
,	EscalationTypeID
,	PreEscalationInputedAt
,	EscalationInputedAt
,	PostEscalationInputedAt
,	FERequestTypeID
,	PriorityReason
,	IsCompleteTopPriority
,	IsTopReport
,	IsImportantClaim
,	CatsCallNo
,	TSRReportNo
,	SafetyVICSNo
,	IsSafetyVicsTrouble
,	IsRelatedWithSafetyVICS
,	SafetyTIRSNo
,	MachineOperationalStatusID
,	AlermCode
,	LogId
,	LogStorageLocation
,	DemandFromCustomerID
,	JobNo
,	SpreadConditionID
,	IsPropulsionIssue
,	PropulsionIssueRankID
,	CustomerSectionName
,	CustomerChargeName
,	CustomerContactAddress
,	WaferPieces
,	WaferInch
,	WaferLot
,	RelatedQVICSIDList
,	bugOccurrenceVer
,	IsCustomerClaimIssuedNo
,	CustomerClaimIssuedNo
,	plateLength
,	plateBreadth
,	platePiece
,	operatedTicketNo
,	operatedTicketNo1
,	operatedTicketNo2
,	operatedTicketNo3
,	releaseInfo
,	releaseInfo_Notag
,	releaseVersion
,	releaseDate
,	M_softWareStatusesID
,	M_softWareClassificationsID
,	RedMineIssueNo
,	priorityID
,	isProcessingInfluence
,	M_OperationBeforeTroubleID
,	M_StatusOfTroubleMomentID
,	CRMIssueNo
,	UID
,	isRelatedWithCRM
,	issuanceMotiveID
,	LocalCorporationID
,	STSFID
,	STSFInputContents
,	STSFInputContents_Notag
,	CreatedAt
,	CreatedBy
,	CreatedByName
,	UpdatedAt
,	UpdatedBy
,	UpdatedByName
,	DeletedAt
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	ID
,	QVICSID
,	Subject
,	Reporter
,	ReporterName
,	WTSCOwner
,	WTSCOwnerName
,	Phenomena
,	Phenomena_Notag
,	RemarksColumn
,	RemarksColumn_Notag
,	StatusID
,	OccurenceDate
,	CompletionDate
,	CallID
,	InquiryID
,	BusinessUnitID
,	IsEscalationTrouble
,	EscalationTypeID
,	PreEscalationInputedAt
,	EscalationInputedAt
,	PostEscalationInputedAt
,	FERequestTypeID
,	PriorityReason
,	IsCompleteTopPriority
,	IsTopReport
,	IsImportantClaim
,	CatsCallNo
,	TSRReportNo
,	SafetyVICSNo
,	IsSafetyVicsTrouble
,	IsRelatedWithSafetyVICS
,	SafetyTIRSNo
,	MachineOperationalStatusID
,	AlermCode
,	LogId
,	LogStorageLocation
,	DemandFromCustomerID
,	JobNo
,	SpreadConditionID
,	IsPropulsionIssue
,	PropulsionIssueRankID
,	CustomerSectionName
,	CustomerChargeName
,	CustomerContactAddress
,	WaferPieces
,	WaferInch
,	WaferLot
,	RelatedQVICSIDList
,	bugOccurrenceVer
,	IsCustomerClaimIssuedNo
,	CustomerClaimIssuedNo
,	plateLength
,	plateBreadth
,	platePiece
,	operatedTicketNo
,	operatedTicketNo1
,	operatedTicketNo2
,	operatedTicketNo3
,	releaseInfo
,	releaseInfo_Notag
,	releaseVersion
,	releaseDate
,	M_softWareStatusesID
,	M_softWareClassificationsID
,	RedMineIssueNo
,	priorityID
,	isProcessingInfluence
,	M_OperationBeforeTroubleID
,	M_StatusOfTroubleMomentID
,	CRMIssueNo
,	UID
,	isRelatedWithCRM
,	issuanceMotiveID
,	LocalCorporationID
,	STSFID
,	STSFInputContents
,	STSFInputContents_Notag
,	CreatedAt
,	CreatedBy
,	CreatedByName
,	UpdatedAt
,	UpdatedBy
,	UpdatedByName
,	DeletedAt
 from transform_data 
)
SELECT * from type_data