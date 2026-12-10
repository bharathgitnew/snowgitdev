/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_COM_EV_PRHI_GMX',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING') AS `POSNR`, 
 	 	try_variant_get(JSONFIELD, '$["PSPHI"]', 'STRING') AS `PSPHI`, 
 	 	try_variant_get(JSONFIELD, '$["UP"]', 'STRING') AS `UP`, 
 	 	try_variant_get(JSONFIELD, '$["DOWN"]', 'STRING') AS `DOWN`, 
 	 	try_variant_get(JSONFIELD, '$["RIGHT"]', 'STRING') AS `RIGHT`, 
 	 	try_variant_get(JSONFIELD, '$["LEFT"]', 'STRING') AS `LEFT`, 
 	 	try_variant_get(JSONFIELD, '$["PBUKR"]', 'STRING') AS `PBUKR`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_COM_EV_PRHI_GMX') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_COM_EV_PRHI_GMX') }})
	),
	
	transform_data as (
	SELECT 
		`POSNR`, 
 	 	`PSPHI`, 
 	 	`UP`, 
 	 	`DOWN`, 
 	 	`RIGHT`, 
 	 	`LEFT`, 
 	 	`PBUKR`, 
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
		CAST(`POSNR` AS VARCHAR) AS `POSNR`, 
 	 	CAST(`PSPHI` AS VARCHAR) AS `PSPHI`, 
 	 	CAST(`UP` AS VARCHAR) AS `UP`, 
 	 	CAST(`DOWN` AS VARCHAR) AS `DOWN`, 
 	 	CAST(`RIGHT` AS VARCHAR) AS `RIGHT`, 
 	 	CAST(`LEFT` AS VARCHAR) AS `LEFT`, 
 	 	CAST(`PBUKR` AS NVARCHAR) AS `PBUKR`, 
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