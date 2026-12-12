/************
Model file generated from legacy93DbtTemplateUtility.ipynb 
*************/


{{ config(
    	materialized='tel_incremental',
    	incremental_strategy='insert_overwrite',
    	alias='TEA93TEL_REPORTING_BAANV_TEA_CUSTOMERS',
    	transient=false
) }} 

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["CUSTOMER_CODE"]', 'STRING') AS `CUSTOMER_CODE`, 
 	 	try_variant_get(JSONFIELD, '$["CUSTOMER"]', 'STRING') AS `CUSTOMER`, 
 	 	try_variant_get(JSONFIELD, '$["ADDRESS_NAME"]', 'STRING') AS `ADDRESS_NAME`, 
 	 	try_variant_get(JSONFIELD, '$["ADDRESS"]', 'STRING') AS `ADDRESS`, 
 	 	try_variant_get(JSONFIELD, '$["CITY"]', 'STRING') AS `CITY`, 
 	 	try_variant_get(JSONFIELD, '$["STATE_PROVINCE"]', 'STRING') AS `STATE_PROVINCE`, 
 	 	try_variant_get(JSONFIELD, '$["POSTAL_CODE"]', 'STRING') AS `POSTAL_CODE`, 
 	 	try_variant_get(JSONFIELD, '$["COUNTRY"]', 'STRING') AS `COUNTRY`, 
 	 	try_variant_get(JSONFIELD, '$["TELEPHONE"]', 'STRING') AS `TELEPHONE`, 
 	 	try_variant_get(JSONFIELD, '$["FAX"]', 'STRING') AS `FAX`, 
 	 	try_variant_get(JSONFIELD, '$["CURRENCY"]', 'STRING') AS `CURRENCY`, 
 	 	try_variant_get(JSONFIELD, '$["TERMS_OF_DELIVERY"]', 'STRING') AS `TERMS_OF_DELIVERY`, 
 	 	try_variant_get(JSONFIELD, '$["ORDER_DISCOUNT"]', 'STRING') AS `ORDER_DISCOUNT`, 
 	 	try_variant_get(JSONFIELD, '$["LINE_OF_BUSINESS"]', 'STRING') AS `LINE_OF_BUSINESS`, 
 	 	try_variant_get(JSONFIELD, '$["OUR_SUPPLIER_NO"]', 'STRING') AS `OUR_SUPPLIER_NO`, 
 	 	try_variant_get(JSONFIELD, '$["SALES_REPRESENTATIVE"]', 'STRING') AS `SALES_REPRESENTATIVE`, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DATE_INVOICED"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS DATE_INVOICED, 
 	 	try_variant_get(JSONFIELD, '$["EXTRA_DAYS"]', 'STRING') AS `EXTRA_DAYS`, 
 	 	try_variant_get(JSONFIELD, '$["CUSTOMER_PRICE_LIST"]', 'STRING') AS `CUSTOMER_PRICE_LIST`, 
 	 	try_variant_get(JSONFIELD, '$["CREDIT_LIMIT"]', 'STRING') AS `CREDIT_LIMIT`, 
 	 	try_variant_get(JSONFIELD, '$["GENERAL_BP_STATUS"]', 'STRING') AS `GENERAL_BP_STATUS`, 
 	 	try_variant_get(JSONFIELD, '$["INV_TO_BP_STATUS"]', 'STRING') AS `INV_TO_BP_STATUS`
	FROM {{ source('LEGACY93','BAANV_TEA_CUSTOMERS') }}
    WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('LEGACY93','BAANV_TEA_CUSTOMERS') }})
),

transform_data as (
	SELECT 
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
		`CUSTOMER_CODE`, 
 	 	`CUSTOMER`, 
 	 	`ADDRESS_NAME`, 
 	 	`ADDRESS`, 
 	 	`CITY`, 
 	 	`STATE_PROVINCE`, 
 	 	`POSTAL_CODE`, 
 	 	`COUNTRY`, 
 	 	`TELEPHONE`, 
 	 	`FAX`, 
 	 	`CURRENCY`, 
 	 	`TERMS_OF_DELIVERY`, 
 	 	`ORDER_DISCOUNT`, 
 	 	`LINE_OF_BUSINESS`, 
 	 	`OUR_SUPPLIER_NO`, 
 	 	`SALES_REPRESENTATIVE`, 
 	 	`DATE_INVOICED`, 
 	 	`EXTRA_DAYS`, 
 	 	`CUSTOMER_PRICE_LIST`, 
 	 	`CREDIT_LIMIT`, 
 	 	`GENERAL_BP_STATUS`, 
 	 	`INV_TO_BP_STATUS`
	FROM source_data
),

type_data as (
	SELECT
	    cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
		cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
		cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
		`CUSTOMER_CODE`, 
		`CUSTOMER`, 
		`ADDRESS_NAME`, 
		`ADDRESS`, 
		`CITY`, 
		`STATE_PROVINCE`, 
		`POSTAL_CODE`, 
		`COUNTRY`, 
		`TELEPHONE`, 
		`FAX`, 
		`CURRENCY`, 
		`TERMS_OF_DELIVERY`, 
 	 	CAST(`ORDER_DISCOUNT` AS NUMBER(38,10)) AS `ORDER_DISCOUNT`, 
		`LINE_OF_BUSINESS`, 
		`OUR_SUPPLIER_NO`, 
		`SALES_REPRESENTATIVE`, 
 	 	CAST(`DATE_INVOICED` AS TIMESTAMP_LTZ(9)) AS `DATE_INVOICED`, 
 	 	CAST(`EXTRA_DAYS` AS SMALLINT) AS `EXTRA_DAYS`, 
		`CUSTOMER_PRICE_LIST`, 
 	 	CAST(`CREDIT_LIMIT` AS NUMBER(38,0)) AS `CREDIT_LIMIT`, 
		`GENERAL_BP_STATUS`, 
		`INV_TO_BP_STATUS`
	FROM transform_data
)

SELECT * FROM type_data