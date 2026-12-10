/************
Model file generated from csdproDbtTemplateUtility.ipynb 
*************/


{{ config(
    	materialized='incremental',
    	incremental_strategy='merge',
    	alias='PERSON_CLASSIFICATION',
    	unique_key = ['PERSON_CLASSIFICATION_ID'],
    	transient=false
) }} 

with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["PERSON_CLASSIFICATION_ID"]', 'STRING') AS `PERSON_CLASSIFICATION_ID`, 
 	 	try_variant_get(JSONFIELD, '$["DESCRIPTION"]', 'STRING') AS `DESCRIPTION`, 
 	 	try_variant_get(JSONFIELD, '$["IS_EMPLOYEE_TYPE"]', 'STRING') AS `IS_EMPLOYEE_TYPE`, 
 	 	try_variant_get(JSONFIELD, '$["SORT_ORDER"]', 'STRING') AS `SORT_ORDER`, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["INACTIVE_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS INACTIVE_DATE
	FROM {{ source('CSDPRO','PERSON_CLASSIFICATION') }}
	{% if is_incremental() %}WHERE  _FILEDATE > IFNULL((SELECT MAX(Hist._FILEDATE) FROM {{ source('CSDPRO','PERSON_CLASSIFICATION') }} Hist),'1970-01-01'){% endif %}
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["PERSON_CLASSIFICATION_ID"]', 'STRING')  ORDER BY _FILENAME DESC,_FILEDATE DESC )) = 1
),

transform_data as (
	SELECT 
		`PERSON_CLASSIFICATION_ID`, 
 	 	`DESCRIPTION`, 
 	 	`IS_EMPLOYEE_TYPE`, 
 	 	`SORT_ORDER`, 
 	 	`INACTIVE_DATE`,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
		SHA2('hash_me') AS _ROW_HASH -- Adds column to table on full refresh.
	FROM source_data
),

type_data as (
	SELECT
		CAST(`PERSON_CLASSIFICATION_ID` AS NUMBER(38,0)) AS `PERSON_CLASSIFICATION_ID`, 
 	 	CAST(`DESCRIPTION` AS VARCHAR(16777216)) AS `DESCRIPTION`, 
 	 	CAST(`IS_EMPLOYEE_TYPE` AS NUMBER(38,0)) AS `IS_EMPLOYEE_TYPE`, 
 	 	CAST(`SORT_ORDER` AS NUMBER(38,0)) AS `SORT_ORDER`, 
 	 	CAST(`INACTIVE_DATE` AS TIMESTAMP_LTZ(9)) AS `INACTIVE_DATE`,
		CAST(AUDIT_LOG_ID AS VARCHAR(128)) AS AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
	FROM transform_data
)

SELECT * FROM type_data