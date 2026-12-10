/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_COM_EV_T006A_GMX',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["SPRAS"]', 'STRING') AS `SPRAS`, 
 	 	try_variant_get(JSONFIELD, '$["MSEHI"]', 'STRING') AS `MSEHI`, 
 	 	try_variant_get(JSONFIELD, '$["MSEH3"]', 'STRING') AS `MSEH3`, 
 	 	try_variant_get(JSONFIELD, '$["MSEH6"]', 'STRING') AS `MSEH6`, 
 	 	try_variant_get(JSONFIELD, '$["MSEHT"]', 'STRING') AS `MSEHT`, 
 	 	try_variant_get(JSONFIELD, '$["MSEHL"]', 'STRING') AS `MSEHL`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_COM_EV_T006A_GMX') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_COM_EV_T006A_GMX') }})
	),
	
	transform_data as (
	SELECT 
		`SPRAS`, 
 	 	`MSEHI`, 
 	 	`MSEH3`, 
 	 	`MSEH6`, 
 	 	`MSEHT`, 
 	 	`MSEHL`, 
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
 	 	CAST(`MSEHI` AS NVARCHAR) AS `MSEHI`, 
 	 	CAST(`MSEH3` AS NVARCHAR) AS `MSEH3`, 
 	 	CAST(`MSEH6` AS NVARCHAR) AS `MSEH6`, 
 	 	CAST(`MSEHT` AS NVARCHAR) AS `MSEHT`, 
 	 	CAST(`MSEHL` AS NVARCHAR) AS `MSEHL`, 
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