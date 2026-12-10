/************
Model file generated from legacy93DbtTemplateUtility.ipynb 
*************/


{{ config(
    	materialized='incremental',
    	incremental_strategy='insert_overwrite',
    	alias='BAANV_ADMIN_BUSINESS_PARTNERS',
    	transient=false
) }} 

with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["SOURCE"]', 'STRING') AS `SOURCE`, 
 	 	try_variant_get(JSONFIELD, '$["BPID"]', 'STRING') AS `BPID`, 
 	 	try_variant_get(JSONFIELD, '$["COMPANY"]', 'STRING') AS `COMPANY`, 
 	 	try_variant_get(JSONFIELD, '$["BP_NAME"]', 'STRING') AS `BP_NAME`, 
 	 	try_variant_get(JSONFIELD, '$["INVOICE_TO_ROLE"]', 'STRING') AS `INVOICE_TO_ROLE`, 
 	 	try_variant_get(JSONFIELD, '$["SHIP_TO_ROLE"]', 'STRING') AS `SHIP_TO_ROLE`, 
 	 	try_variant_get(JSONFIELD, '$["SOLD_TO_ROLE"]', 'STRING') AS `SOLD_TO_ROLE`, 
 	 	try_variant_get(JSONFIELD, '$["PAY_BY_ROLE"]', 'STRING') AS `PAY_BY_ROLE`, 
 	 	try_variant_get(JSONFIELD, '$["INVOICE_FROM_ROLE"]', 'STRING') AS `INVOICE_FROM_ROLE`, 
 	 	try_variant_get(JSONFIELD, '$["TERMS_OF_PAYMENT"]', 'STRING') AS `TERMS_OF_PAYMENT`, 
 	 	try_variant_get(JSONFIELD, '$["PAYMENT_METHOD"]', 'STRING') AS `PAYMENT_METHOD`, 
 	 	try_variant_get(JSONFIELD, '$["FINANCIAL_SUPPLIER_GROUP"]', 'STRING') AS `FINANCIAL_SUPPLIER_GROUP`, 
 	 	try_variant_get(JSONFIELD, '$["CURRENCY"]', 'STRING') AS `CURRENCY`, 
 	 	try_variant_get(JSONFIELD, '$["SHIP_FROM_ROLE"]', 'STRING') AS `SHIP_FROM_ROLE`, 
 	 	try_variant_get(JSONFIELD, '$["BUY_FROM_BY_ROLE"]', 'STRING') AS `BUY_FROM_BY_ROLE`, 
 	 	try_variant_get(JSONFIELD, '$["PAY_TO_ROLE"]', 'STRING') AS `PAY_TO_ROLE`
	FROM {{ source('LEGACY93','BAANV_ADMIN_BUSINESS_PARTNERS') }}
    WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('LEGACY93','BAANV_ADMIN_BUSINESS_PARTNERS') }})
),

transform_data as (
	SELECT 
		`SOURCE`, 
 	 	`BPID`, 
 	 	`COMPANY`, 
 	 	`BP_NAME`, 
 	 	`INVOICE_TO_ROLE`, 
 	 	`SHIP_TO_ROLE`, 
 	 	`SOLD_TO_ROLE`, 
 	 	`PAY_BY_ROLE`, 
 	 	`INVOICE_FROM_ROLE`, 
 	 	`TERMS_OF_PAYMENT`, 
 	 	`PAYMENT_METHOD`, 
 	 	`FINANCIAL_SUPPLIER_GROUP`, 
 	 	`CURRENCY`, 
 	 	`SHIP_FROM_ROLE`, 
 	 	`BUY_FROM_BY_ROLE`, 
 	 	`PAY_TO_ROLE`,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
		SHA2('hash_me') AS _ROW_HASH
	FROM source_data
),

type_data as (
	SELECT
		AUDIT_LOG_ID,
		_ROW_HASH,
		`SOURCE`, 
		`BPID`, 
		`COMPANY`, 
		`BP_NAME`, 
		`INVOICE_TO_ROLE`, 
		`SHIP_TO_ROLE`, 
		`SOLD_TO_ROLE`, 
		`PAY_BY_ROLE`, 
		`INVOICE_FROM_ROLE`, 
		`TERMS_OF_PAYMENT`, 
		`PAYMENT_METHOD`, 
		`FINANCIAL_SUPPLIER_GROUP`, 
		`CURRENCY`, 
		`SHIP_FROM_ROLE`, 
		`BUY_FROM_BY_ROLE`, 
		`PAY_TO_ROLE`
	FROM transform_data
)

SELECT * FROM type_data