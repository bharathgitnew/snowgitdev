/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_SDM_EV_A901_GMX',
    	  unique_key = [''],
    	  transient=false,
		  enabled=false
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["KAPPL"]', 'STRING') AS `KAPPL`, 
 	 	try_variant_get(JSONFIELD, '$["KSCHL"]', 'STRING') AS `KSCHL`, 
 	 	try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING') AS `VKORG`, 
 	 	try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING') AS `KUNNR`, 
 	 	try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS `MATNR`, 
 	 	try_variant_get(JSONFIELD, '$["DATBI"]', 'STRING') AS `DATBI`, 
 	 	try_variant_get(JSONFIELD, '$["DATAB"]', 'STRING') AS `DATAB`, 
 	 	try_variant_get(JSONFIELD, '$["KNUMH"]', 'STRING') AS `KNUMH`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_SDM_EV_A901_GMX') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_SDM_EV_A901_GMX') }})
	),
	
	transform_data as (
	SELECT 
		`KAPPL`, 
 	 	`KSCHL`, 
 	 	`VKORG`, 
 	 	`KUNNR`, 
 	 	`MATNR`, 
 	 	`DATBI`, 
 	 	`DATAB`, 
 	 	`KNUMH`, 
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
		CAST(`KAPPL` AS NVARCHAR) AS `KAPPL`, 
 	 	CAST(`KSCHL` AS NVARCHAR) AS `KSCHL`, 
 	 	CAST(`VKORG` AS NVARCHAR) AS `VKORG`, 
 	 	CAST(`KUNNR` AS NVARCHAR) AS `KUNNR`, 
 	 	CAST(`MATNR` AS NVARCHAR) AS `MATNR`, 
 	 	CAST(`DATBI` AS TIMESTAMP) AS `DATBI`, 
 	 	CAST(`DATAB` AS TIMESTAMP) AS `DATAB`, 
 	 	CAST(`KNUMH` AS NVARCHAR) AS `KNUMH`, 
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