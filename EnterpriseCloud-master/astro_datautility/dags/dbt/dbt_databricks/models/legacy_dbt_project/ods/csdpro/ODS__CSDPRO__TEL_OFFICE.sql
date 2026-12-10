/************
Model file generated from csdproDbtTemplateUtility.ipynb 
*************/


{{ config(
    	materialized='incremental',
    	incremental_strategy='merge',
    	alias='TEL_OFFICE',
    	unique_key = ['TEL_OFFICE_ID'],
    	transient=false
) }} 

with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["TEL_OFFICE_ID"]', 'STRING') AS `TEL_OFFICE_ID`, 
 	 	try_variant_get(JSONFIELD, '$["DESCRIPTION"]', 'STRING') AS `DESCRIPTION`, 
 	 	try_variant_get(JSONFIELD, '$["OFFICE_CODE"]', 'STRING') AS `OFFICE_CODE`, 
 	 	try_variant_get(JSONFIELD, '$["ADDRESS"]', 'STRING') AS `ADDRESS`, 
 	 	try_variant_get(JSONFIELD, '$["CITY"]', 'STRING') AS `CITY`, 
 	 	try_variant_get(JSONFIELD, '$["POSTAL_CODE"]', 'STRING') AS `POSTAL_CODE`, 
 	 	try_variant_get(JSONFIELD, '$["COUNTRY"]', 'STRING') AS `COUNTRY`, 
 	 	try_variant_get(JSONFIELD, '$["STATE_PROVINCE"]', 'STRING') AS `STATE_PROVINCE`, 
 	 	try_variant_get(JSONFIELD, '$["SORT_ORDER"]', 'STRING') AS `SORT_ORDER`, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["INACTIVE_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS INACTIVE_DATE
	FROM {{ source('CSDPRO','TEL_OFFICE') }}
	{% if is_incremental() %}WHERE  _FILEDATE > IFNULL((SELECT MAX(Hist._FILEDATE) FROM {{ source('CSDPRO','TEL_OFFICE') }} Hist),'1970-01-01'){% endif %}
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["TEL_OFFICE_ID"]', 'STRING')  ORDER BY _FILENAME DESC,_FILEDATE DESC )) = 1
),

transform_data as (
	SELECT 
		`TEL_OFFICE_ID`, 
 	 	`DESCRIPTION`, 
 	 	`OFFICE_CODE`, 
 	 	`ADDRESS`, 
 	 	`CITY`, 
 	 	`POSTAL_CODE`, 
 	 	`COUNTRY`, 
 	 	`STATE_PROVINCE`, 
 	 	`SORT_ORDER`, 
 	 	`INACTIVE_DATE`,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
		SHA2('hash_me') AS _ROW_HASH -- Adds column to table on full refresh.
	FROM source_data
),

type_data as (
	SELECT
		CAST(`TEL_OFFICE_ID` AS NUMBER(38,0)) AS `TEL_OFFICE_ID`, 
 	 	CAST(`DESCRIPTION` AS VARCHAR(16777216)) AS `DESCRIPTION`, 
 	 	CAST(`OFFICE_CODE` AS VARCHAR(16777216)) AS `OFFICE_CODE`, 
 	 	CAST(`ADDRESS` AS VARCHAR(16777216)) AS `ADDRESS`, 
 	 	CAST(`CITY` AS VARCHAR(16777216)) AS `CITY`, 
 	 	CAST(`POSTAL_CODE` AS VARCHAR(16777216)) AS `POSTAL_CODE`, 
 	 	CAST(`COUNTRY` AS VARCHAR(16777216)) AS `COUNTRY`, 
 	 	CAST(`STATE_PROVINCE` AS VARCHAR(16777216)) AS `STATE_PROVINCE`, 
 	 	CAST(`SORT_ORDER` AS NUMBER(38,0)) AS `SORT_ORDER`, 
 	 	CAST(`INACTIVE_DATE` AS TIMESTAMP_LTZ(9)) AS `INACTIVE_DATE`,
		CAST(AUDIT_LOG_ID AS VARCHAR(128)) AS AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
	FROM transform_data
)

SELECT * FROM type_data