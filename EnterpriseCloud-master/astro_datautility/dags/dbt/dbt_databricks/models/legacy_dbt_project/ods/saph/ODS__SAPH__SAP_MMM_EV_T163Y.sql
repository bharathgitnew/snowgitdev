/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_MMM_EV_T163Y',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["SPRAS"]', 'STRING') AS `SPRAS`, 
 	 	try_variant_get(JSONFIELD, '$["PSTYP"]', 'STRING') AS `PSTYP`, 
 	 	try_variant_get(JSONFIELD, '$["PTEXT"]', 'STRING') AS `PTEXT`, 
 	 	try_variant_get(JSONFIELD, '$["EPSTP"]', 'STRING') AS `EPSTP`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_MMM_EV_T163Y') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_MMM_EV_T163Y') }})
	),
	
	transform_data as (
	SELECT 
		`SPRAS`, 
 	 	`PSTYP`, 
 	 	`PTEXT`, 
 	 	`EPSTP`, 
 	 	`DELFLAG`, 
 	 	`CDCHANGENR`, 
 	 	`PSL_INSDATE`, 
 	 	`PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH -- Adds column to table on full refresh.
	from source_data
	),
	
	type_data as (
	SELECT
		CAST(`SPRAS` AS NVARCHAR) AS `SPRAS`, 
 	 	CAST(`PSTYP` AS NVARCHAR) AS `PSTYP`, 
 	 	CAST(`PTEXT` AS NVARCHAR) AS `PTEXT`, 
 	 	CAST(`EPSTP` AS NVARCHAR) AS `EPSTP`, 
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`, 
 	 	CAST(`CDCHANGENR` AS NVARCHAR) AS `CDCHANGENR`, 
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`, 
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`,
		cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH
	from transform_data
	)

	select * from type_data