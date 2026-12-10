/************
Model file generated from csdproDbtTemplateUtility.ipynb 
*************/


{{ config(
    	materialized='incremental',
    	incremental_strategy='merge',
    	alias='BAAN_FAB',
    	unique_key = ['BAAN_FAB_ID'],
    	transient=false
) }} 

with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["BAAN_FAB_ID"]', 'STRING') AS `BAAN_FAB_ID`, 
 	 	try_variant_get(JSONFIELD, '$["BAAN_BP_ID"]', 'STRING') AS `BAAN_BP_ID`, 
 	 	try_variant_get(JSONFIELD, '$["NAME"]', 'STRING') AS `NAME`, 
 	 	try_variant_get(JSONFIELD, '$["STREET_ADDRESS"]', 'STRING') AS `STREET_ADDRESS`, 
 	 	try_variant_get(JSONFIELD, '$["CITY"]', 'STRING') AS `CITY`, 
 	 	try_variant_get(JSONFIELD, '$["STATE_PROVINCE"]', 'STRING') AS `STATE_PROVINCE`, 
 	 	try_variant_get(JSONFIELD, '$["POSTAL_CODE"]', 'STRING') AS `POSTAL_CODE`, 
 	 	try_variant_get(JSONFIELD, '$["COUNTRY"]', 'STRING') AS `COUNTRY`, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["INACTIVE_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS INACTIVE_DATE, 
 	 	try_variant_get(JSONFIELD, '$["BAAN_FAB_CODE"]', 'STRING') AS `BAAN_FAB_CODE`, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["CREATED_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS CREATED_DATE, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["MODIFIED_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS MODIFIED_DATE
	FROM {{ source('CSDPRO','BAAN_FAB') }}
	{% if is_incremental() %}WHERE  _FILEDATE > IFNULL((SELECT MAX(Hist._FILEDATE) FROM {{ source('CSDPRO','BAAN_FAB') }} Hist),'1970-01-01'){% endif %}
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["BAAN_FAB_ID"]', 'STRING')  ORDER BY _FILENAME DESC,_FILEDATE DESC )) = 1
),

transform_data as (
	SELECT 
		`BAAN_FAB_ID`, 
 	 	`BAAN_BP_ID`, 
 	 	`NAME`, 
 	 	`STREET_ADDRESS`, 
 	 	`CITY`, 
 	 	`STATE_PROVINCE`, 
 	 	`POSTAL_CODE`, 
 	 	`COUNTRY`, 
 	 	`INACTIVE_DATE`, 
 	 	`BAAN_FAB_CODE`, 
 	 	`CREATED_DATE`, 
 	 	`MODIFIED_DATE`,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
		SHA2('hash_me') AS _ROW_HASH -- Adds column to table on full refresh.
	FROM source_data
),

type_data as (
	SELECT
		CAST(`BAAN_FAB_ID` AS VARCHAR(16777216)) AS `BAAN_FAB_ID`, 
 	 	CAST(`BAAN_BP_ID` AS VARCHAR(16777216)) AS `BAAN_BP_ID`, 
 	 	CAST(`NAME` AS VARCHAR(16777216)) AS `NAME`, 
 	 	CAST(`STREET_ADDRESS` AS VARCHAR(16777216)) AS `STREET_ADDRESS`, 
 	 	CAST(`CITY` AS VARCHAR(16777216)) AS `CITY`, 
 	 	CAST(`STATE_PROVINCE` AS VARCHAR(16777216)) AS `STATE_PROVINCE`, 
 	 	CAST(`POSTAL_CODE` AS VARCHAR(16777216)) AS `POSTAL_CODE`, 
 	 	CAST(`COUNTRY` AS VARCHAR(16777216)) AS `COUNTRY`, 
 	 	CAST(`INACTIVE_DATE` AS TIMESTAMP_LTZ(9)) AS `INACTIVE_DATE`, 
 	 	CAST(`BAAN_FAB_CODE` AS VARCHAR(16777216)) AS `BAAN_FAB_CODE`, 
 	 	CAST(`CREATED_DATE` AS TIMESTAMP_LTZ(9)) AS `CREATED_DATE`, 
 	 	CAST(`MODIFIED_DATE` AS TIMESTAMP_LTZ(9)) AS `MODIFIED_DATE`,
		CAST(AUDIT_LOG_ID AS VARCHAR(128)) AS AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
	FROM transform_data
)

SELECT * FROM type_data