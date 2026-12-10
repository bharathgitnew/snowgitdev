/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_MMM_EV_T001L',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`, 
 	 	try_variant_get(JSONFIELD, '$["LGORT"]', 'STRING') AS `LGORT`, 
 	 	try_variant_get(JSONFIELD, '$["LGOBE"]', 'STRING') AS `LGOBE`, 
 	 	try_variant_get(JSONFIELD, '$["SPART"]', 'STRING') AS `SPART`, 
 	 	try_variant_get(JSONFIELD, '$["DISKZ"]', 'STRING') AS `DISKZ`, 
 	 	try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING') AS `VKORG`, 
 	 	try_variant_get(JSONFIELD, '$["VTWEG"]', 'STRING') AS `VTWEG`, 
 	 	try_variant_get(JSONFIELD, '$["VSTEL"]', 'STRING') AS `VSTEL`, 
 	 	try_variant_get(JSONFIELD, '$["LIFNR"]', 'STRING') AS `LIFNR`, 
 	 	try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING') AS `KUNNR`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_MMM_EV_T001L') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_MMM_EV_T001L') }})
	),
	
	transform_data as (
	SELECT 
		`WERKS`, 
 	 	`LGORT`, 
 	 	`LGOBE`, 
 	 	`SPART`, 
 	 	`DISKZ`, 
 	 	`VKORG`, 
 	 	`VTWEG`, 
 	 	`VSTEL`, 
 	 	`LIFNR`, 
 	 	`KUNNR`, 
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
		CAST(`WERKS` AS NVARCHAR) AS `WERKS`, 
 	 	CAST(`LGORT` AS NVARCHAR) AS `LGORT`, 
 	 	CAST(`LGOBE` AS NVARCHAR) AS `LGOBE`, 
 	 	CAST(`SPART` AS NVARCHAR) AS `SPART`, 
 	 	CAST(`DISKZ` AS NVARCHAR) AS `DISKZ`, 
 	 	CAST(`VKORG` AS NVARCHAR) AS `VKORG`, 
 	 	CAST(`VTWEG` AS NVARCHAR) AS `VTWEG`, 
 	 	CAST(`VSTEL` AS NVARCHAR) AS `VSTEL`, 
 	 	CAST(`LIFNR` AS NVARCHAR) AS `LIFNR`, 
 	 	CAST(`KUNNR` AS NVARCHAR) AS `KUNNR`, 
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