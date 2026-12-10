/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_MMM_EV_T156',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["BWART"]', 'STRING') AS `BWART`, 
 	 	try_variant_get(JSONFIELD, '$["SHKZG"]', 'STRING') AS `SHKZG`, 
 	 	try_variant_get(JSONFIELD, '$["KZBWA"]', 'STRING') AS `KZBWA`, 
 	 	try_variant_get(JSONFIELD, '$["XSTBW"]', 'STRING') AS `XSTBW`, 
 	 	try_variant_get(JSONFIELD, '$["KZMHD"]', 'STRING') AS `KZMHD`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_MMM_EV_T156') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_MMM_EV_T156') }})
	),
	
	transform_data as (
	SELECT 
		`BWART`, 
 	 	`SHKZG`, 
 	 	`KZBWA`, 
 	 	`XSTBW`, 
 	 	`KZMHD`, 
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
		CAST(`BWART` AS NVARCHAR) AS `BWART`, 
 	 	CAST(`SHKZG` AS NVARCHAR) AS `SHKZG`, 
 	 	CAST(`KZBWA` AS NVARCHAR) AS `KZBWA`, 
 	 	CAST(`XSTBW` AS NVARCHAR) AS `XSTBW`, 
 	 	CAST(`KZMHD` AS NVARCHAR) AS `KZMHD`, 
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