{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_INQUIRIES'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["QVICSID"]', 'NUMBER(38,0)') AS QVICSID,
	try_variant_get(JSONFIELD, '$["Reporter"]', 'STRING') AS Reporter,
	try_variant_get(JSONFIELD, '$["ReporterName"]', 'STRING') AS ReporterName,
	try_variant_get(JSONFIELD, '$["Subject"]', 'STRING') AS Subject,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["InquiryDate"]', 'STRING'),'/Date()/')) AS InquiryDate,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["CompletionDate"]', 'STRING'),'/Date()/')) AS CompletionDate,
	try_variant_get(JSONFIELD, '$["LocalCorporationID"]', 'NUMBER(38,0)') AS LocalCorporationID,
	try_variant_get(JSONFIELD, '$["StatusID"]', 'NUMBER(38,0)') AS StatusID,
	try_variant_get(JSONFIELD, '$["ClassificationID"]', 'NUMBER(38,0)') AS ClassificationID,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["CreatedAt"]', 'STRING'),'/Date()/')) AS CreatedAt,
	try_variant_get(JSONFIELD, '$["CreatedBy"]', 'STRING') AS CreatedBy,
	try_variant_get(JSONFIELD, '$["CreatedByName"]', 'STRING') AS CreatedByName,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["UpdatedAt"]', 'STRING'),'/Date()/')) AS UpdatedAt,
	try_variant_get(JSONFIELD, '$["UpdatedBy"]', 'STRING') AS UpdatedBy,
	try_variant_get(JSONFIELD, '$["UpdatedByName"]', 'STRING') AS UpdatedByName,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["DeletedAt"]', 'STRING'),'/Date()/')) AS DeletedAt,
	try_variant_get(JSONFIELD, '$["MachineLogStatusID"]', 'NUMBER(38,0)') AS MachineLogStatusID,
	try_variant_get(JSONFIELD, '$["LogStorageLocation"]', 'STRING') AS LogStorageLocation,
	try_variant_get(JSONFIELD, '$["priorityID"]', 'NUMBER(38,0)') AS priorityID,
	try_variant_get(JSONFIELD, '$["RelatedQVICSIDList"]', 'STRING') AS RelatedQVICSIDList,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'Inquiries') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'Inquiries') }})
    )
    ,transform_data as
    (
    SELECT
	_FILEDATE
,	_FILENAME
,	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	ID
,	QVICSID
,	Reporter
,	ReporterName
,	Subject
,	InquiryDate
,	CompletionDate
,	LocalCorporationID
,	StatusID
,	ClassificationID
,	CreatedAt
,	CreatedBy
,	CreatedByName
,	UpdatedAt
,	UpdatedBy
,	UpdatedByName
,	DeletedAt
,	MachineLogStatusID
,	LogStorageLocation
,	priorityID
,	RelatedQVICSIDList
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	ID
,	QVICSID
,	Reporter
,	ReporterName
,	Subject
,	InquiryDate
,	CompletionDate
,	LocalCorporationID
,	StatusID
,	ClassificationID
,	CreatedAt
,	CreatedBy
,	CreatedByName
,	UpdatedAt
,	UpdatedBy
,	UpdatedByName
,	DeletedAt
,	MachineLogStatusID
,	LogStorageLocation
,	priorityID
,	RelatedQVICSIDList
 from transform_data 
)
SELECT * from type_data