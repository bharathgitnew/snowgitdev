/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_AAM_EV_ANLH_GMX',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`, 
 	 	try_variant_get(JSONFIELD, '$["ANLN1"]', 'STRING') AS `ANLN1`, 
 	 	try_variant_get(JSONFIELD, '$["LUNTN"]', 'STRING') AS `LUNTN`, 
 	 	try_variant_get(JSONFIELD, '$["LANEP"]', 'STRING') AS `LANEP`, 
 	 	try_variant_get(JSONFIELD, '$["ANUPD"]', 'STRING') AS `ANUPD`, 
 	 	try_variant_get(JSONFIELD, '$["FUNTN"]', 'STRING') AS `FUNTN`, 
 	 	try_variant_get(JSONFIELD, '$["ANLHTXT"]', 'STRING') AS `ANLHTXT`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_AAM_EV_ANLH_GMX') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_AAM_EV_ANLH_GMX') }})
	),
	
	transform_data as (
	SELECT 
		`BUKRS`, 
 	 	`ANLN1`, 
 	 	`LUNTN`, 
 	 	`LANEP`, 
 	 	`ANUPD`, 
 	 	`FUNTN`, 
 	 	`ANLHTXT`, 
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
		CAST(`BUKRS` AS NVARCHAR) AS `BUKRS`, 
 	 	CAST(`ANLN1` AS NVARCHAR) AS `ANLN1`, 
 	 	CAST(`LUNTN` AS NVARCHAR) AS `LUNTN`, 
 	 	CAST(`LANEP` AS VARCHAR) AS `LANEP`, 
 	 	CAST(`ANUPD` AS NVARCHAR) AS `ANUPD`, 
 	 	CAST(`FUNTN` AS NVARCHAR) AS `FUNTN`, 
 	 	CAST(`ANLHTXT` AS NVARCHAR) AS `ANLHTXT`, 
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