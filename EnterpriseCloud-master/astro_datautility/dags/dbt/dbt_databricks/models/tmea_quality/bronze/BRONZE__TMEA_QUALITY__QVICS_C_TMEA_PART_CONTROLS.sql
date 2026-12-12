{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_PART_CONTROLS'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["PartID"]', 'NUMBER(38,0)') AS PartID,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["registeredAt"]', 'STRING'),'/Date()/')) AS registeredAt,
	try_variant_get(JSONFIELD, '$["sendingChargePerson"]', 'STRING') AS sendingChargePerson,
	try_variant_get(JSONFIELD, '$["sendingChargePersonName"]', 'STRING') AS sendingChargePersonName,
	try_variant_get(JSONFIELD, '$["shippingChargePerson"]', 'STRING') AS shippingChargePerson,
	try_variant_get(JSONFIELD, '$["shippingChargePersonName"]', 'STRING') AS shippingChargePersonName,
	try_variant_get(JSONFIELD, '$["shippingAddress"]', 'STRING') AS shippingAddress,
	try_variant_get(JSONFIELD, '$["shippingMethod"]', 'STRING') AS shippingMethod,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["shippingScheduleDate"]', 'STRING'),'/Date()/')) AS shippingScheduleDate,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["ArrivalDate"]', 'STRING'),'/Date()/')) AS ArrivalDate,
	try_variant_get(JSONFIELD, '$["Notes"]', 'STRING') AS Notes,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["CreatedAt"]', 'STRING'),'/Date()/')) AS CreatedAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["UpdatedAt"]', 'STRING'),'/Date()/')) AS UpdatedAt,
	try_variant_get(JSONFIELD, '$["PartDisposal"]', 'STRING') AS PartDisposal,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["DisposalDate"]', 'STRING'),'/Date()/')) AS DisposalDate,
	try_variant_get(JSONFIELD, '$["PartArchiveDepartment"]', 'STRING') AS PartArchiveDepartment,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'Part_Controls') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'Part_Controls') }})
    )
    ,transform_data as
    (
    SELECT
	_FILEDATE
,	_FILENAME
,	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	ID
,	PartID
,	registeredAt
,	sendingChargePerson
,	sendingChargePersonName
,	shippingChargePerson
,	shippingChargePersonName
,	shippingAddress
,	shippingMethod
,	shippingScheduleDate
,	ArrivalDate
,	Notes
,	CreatedAt
,	UpdatedAt
,	PartDisposal
,	DisposalDate
,	PartArchiveDepartment
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	ID
,	PartID
,	registeredAt
,	sendingChargePerson
,	sendingChargePersonName
,	shippingChargePerson
,	shippingChargePersonName
,	shippingAddress
,	shippingMethod
,	shippingScheduleDate
,	ArrivalDate
,	Notes
,	CreatedAt
,	UpdatedAt
,	PartDisposal
,	DisposalDate
,	PartArchiveDepartment
 from transform_data 
)
SELECT * from type_data