/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_SDM_EV_KNVI_GMX',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING') AS `KUNNR`, 
 	 	try_variant_get(JSONFIELD, '$["ALAND"]', 'STRING') AS `ALAND`, 
 	 	try_variant_get(JSONFIELD, '$["TATYP"]', 'STRING') AS `TATYP`, 
 	 	try_variant_get(JSONFIELD, '$["TAXKD"]', 'STRING') AS `TAXKD`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_SDM_EV_KNVI_GMX') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_SDM_EV_KNVI_GMX') }})
	),
	
	transform_data as (
	SELECT 
		`KUNNR`, 
 	 	`ALAND`, 
 	 	`TATYP`, 
 	 	`TAXKD`, 
 	 	`DELFLAG`, 
 	 	`CDCHANGENR`,
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH -- Adds column to table on full refresh.
	from source_data
	),
	
	type_data as (
	SELECT
		CAST(`KUNNR` AS NVARCHAR) AS `KUNNR`, 
 	 	CAST(`ALAND` AS NVARCHAR) AS `ALAND`, 
 	 	CAST(`TATYP` AS NVARCHAR) AS `TATYP`, 
 	 	CAST(`TAXKD` AS NVARCHAR) AS `TAXKD`, 
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`, 
 	 	CAST(`CDCHANGENR` AS NVARCHAR) AS `CDCHANGENR`,
		cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH
	from transform_data
	)

	select * from type_data