{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_PARTS'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["QVICSID"]', 'NUMBER(38,0)') AS QVICSID,
	try_variant_get(JSONFIELD, '$["PartCategory"]', 'NUMBER(38,0)') AS PartCategory,
	try_variant_get(JSONFIELD, '$["NCDRRequiredStatusID"]', 'NUMBER(38,0)') AS NCDRRequiredStatusID,
	try_variant_get(JSONFIELD, '$["NCDRNumber"]', 'STRING') AS NCDRNumber,
	try_variant_get(JSONFIELD, '$["PartNumber"]', 'STRING') AS PartNumber,
	try_variant_get(JSONFIELD, '$["PartName"]', 'STRING') AS PartName,
	try_variant_get(JSONFIELD, '$["PartType"]', 'STRING') AS PartType,
	try_variant_get(JSONFIELD, '$["PartSN"]', 'STRING') AS PartSN,
	try_variant_get(JSONFIELD, '$["PartSubCategoryID"]', 'NUMBER(38,0)') AS PartSubCategoryID,
	try_variant_get(JSONFIELD, '$["Quantity"]', 'STRING') AS Quantity,
	try_variant_get(JSONFIELD, '$["Manufacturer"]', 'STRING') AS Manufacturer,
	try_variant_get(JSONFIELD, '$["Supplier"]', 'STRING') AS Supplier,
	try_variant_get(JSONFIELD, '$["Country"]', 'STRING') AS Country,
	try_variant_get(JSONFIELD, '$["SONo"]', 'STRING') AS SONo,
	try_variant_get(JSONFIELD, '$["isReturnTarget"]', 'STRING') AS isReturnTarget,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["returnTargetCheckedAt"]', 'STRING'),'/Date()/')) AS returnTargetCheckedAt,
	try_variant_get(JSONFIELD, '$["IsRentalProduct"]', 'STRING') AS IsRentalProduct,
	try_variant_get(JSONFIELD, '$["Notes"]', 'STRING') AS Notes,
	try_variant_get(JSONFIELD, '$["Price"]', 'NUMBER(38,10)') AS Price,
	try_variant_get(JSONFIELD, '$["IsCuPollutionProduct"]', 'STRING') AS IsCuPollutionProduct,
	try_variant_get(JSONFIELD, '$["exchangeID"]', 'NUMBER(38,0)') AS exchangeID,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'Parts') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'Parts') }})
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
,	PartCategory
,	NCDRRequiredStatusID
,	NCDRNumber
,	PartNumber
,	PartName
,	PartType
,	PartSN
,	PartSubCategoryID
,	Quantity
,	Manufacturer
,	Supplier
,	Country
,	SONo
,	isReturnTarget
,	returnTargetCheckedAt
,	IsRentalProduct
,	Notes
,	Price
,	IsCuPollutionProduct
,	exchangeID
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
,	PartCategory
,	NCDRRequiredStatusID
,	NCDRNumber
,	PartNumber
,	PartName
,	PartType
,	PartSN
,	PartSubCategoryID
,	Quantity
,	Manufacturer
,	Supplier
,	Country
,	SONo
,	isReturnTarget
,	returnTargetCheckedAt
,	IsRentalProduct
,	Notes
,	Price
,	IsCuPollutionProduct
,	exchangeID
 from transform_data 
)
SELECT * from type_data