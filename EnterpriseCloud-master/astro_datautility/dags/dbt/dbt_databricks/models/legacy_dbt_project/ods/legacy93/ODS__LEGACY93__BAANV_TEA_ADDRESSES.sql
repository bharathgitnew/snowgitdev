/************
Model file generated from legacy93DbtTemplateUtility.ipynb 
*************/


{{ config(
    	materialized='incremental',
    	incremental_strategy='merge',
    	alias='BAANV_TEA_ADDRESSES',
    	unique_key = ['ADDRESS_CODE'],
    	transient=false
) }} 

with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["ADDRESS_CODE"]', 'STRING') AS `ADDRESS_CODE`, 
 	 	try_variant_get(JSONFIELD, '$["NAME"]', 'STRING') AS `NAME`, 
 	 	try_variant_get(JSONFIELD, '$["NAME2"]', 'STRING') AS `NAME2`, 
 	 	try_variant_get(JSONFIELD, '$["ADDRESS"]', 'STRING') AS `ADDRESS`, 
 	 	try_variant_get(JSONFIELD, '$["ADDRESS2"]', 'STRING') AS `ADDRESS2`, 
 	 	try_variant_get(JSONFIELD, '$["HOUSE_NUMBER"]', 'STRING') AS `HOUSE_NUMBER`, 
 	 	try_variant_get(JSONFIELD, '$["CITY"]', 'STRING') AS `CITY`, 
 	 	try_variant_get(JSONFIELD, '$["CITY2"]', 'STRING') AS `CITY2`, 
 	 	try_variant_get(JSONFIELD, '$["STATE_PROVINCE"]', 'STRING') AS `STATE_PROVINCE`, 
 	 	try_variant_get(JSONFIELD, '$["COUNTRY"]', 'STRING') AS `COUNTRY`, 
 	 	try_variant_get(JSONFIELD, '$["POSTAL_CODE"]', 'STRING') AS `POSTAL_CODE`, 
 	 	try_variant_get(JSONFIELD, '$["ROUTE"]', 'STRING') AS `ROUTE`, 
 	 	try_variant_get(JSONFIELD, '$["TELEPHONE"]', 'STRING') AS `TELEPHONE`, 
 	 	try_variant_get(JSONFIELD, '$["FAX"]', 'STRING') AS `FAX`
	FROM {{ source('LEGACY93','BAANV_TEA_ADDRESSES') }}
	{% if is_incremental() %}WHERE  _FILEDATE > IFNULL((SELECT MAX(Hist._FILEDATE) FROM {{ source('LEGACY93','BAANV_TEA_ADDRESSES') }} Hist),'1970-01-01'){% endif %}
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["ADDRESS_CODE"]', 'STRING')  ORDER BY _FILENAME DESC )) = 1
),

transform_data as (
	SELECT 
		`ADDRESS_CODE`, 
 	 	`NAME`, 
 	 	`NAME2`, 
 	 	`ADDRESS`, 
 	 	`ADDRESS2`, 
 	 	`HOUSE_NUMBER`, 
 	 	`CITY`, 
 	 	`CITY2`, 
 	 	`STATE_PROVINCE`, 
 	 	`COUNTRY`, 
 	 	`POSTAL_CODE`, 
 	 	`ROUTE`, 
 	 	`TELEPHONE`, 
 	 	`FAX`,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
		SHA2('hash_me') AS _ROW_HASH -- Adds column to table on full refresh.
	FROM source_data
),

type_data as (
	SELECT
		CAST(`ADDRESS_CODE` AS VARCHAR(16777216)) AS `ADDRESS_CODE`, 
 	 	CAST(`NAME` AS VARCHAR(16777216)) AS `NAME`, 
 	 	CAST(`NAME2` AS VARCHAR(16777216)) AS `NAME2`, 
 	 	CAST(`ADDRESS` AS VARCHAR(16777216)) AS `ADDRESS`, 
 	 	CAST(`ADDRESS2` AS VARCHAR(16777216)) AS `ADDRESS2`, 
 	 	CAST(`HOUSE_NUMBER` AS VARCHAR(16777216)) AS `HOUSE_NUMBER`, 
 	 	CAST(`CITY` AS VARCHAR(16777216)) AS `CITY`, 
 	 	CAST(`CITY2` AS VARCHAR(16777216)) AS `CITY2`, 
 	 	CAST(`STATE_PROVINCE` AS VARCHAR(16777216)) AS `STATE_PROVINCE`, 
 	 	CAST(`COUNTRY` AS VARCHAR(16777216)) AS `COUNTRY`, 
 	 	CAST(`POSTAL_CODE` AS VARCHAR(16777216)) AS `POSTAL_CODE`, 
 	 	CAST(`ROUTE` AS VARCHAR(16777216)) AS `ROUTE`, 
 	 	CAST(`TELEPHONE` AS VARCHAR(16777216)) AS `TELEPHONE`, 
 	 	CAST(`FAX` AS VARCHAR(16777216)) AS `FAX`,
		CAST(AUDIT_LOG_ID AS VARCHAR(128)) AS AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
	FROM transform_data
)

SELECT * FROM type_data