/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_FIM_EV_T001',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`, 
 	 	try_variant_get(JSONFIELD, '$["BUTXT"]', 'STRING') AS `BUTXT`, 
 	 	try_variant_get(JSONFIELD, '$["LAND1"]', 'STRING') AS `LAND1`, 
 	 	try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS `WAERS`, 
 	 	try_variant_get(JSONFIELD, '$["SPRAS"]', 'STRING') AS `SPRAS`, 
 	 	try_variant_get(JSONFIELD, '$["KTOPL"]', 'STRING') AS `KTOPL`, 
 	 	try_variant_get(JSONFIELD, '$["PERIV"]', 'STRING') AS `PERIV`, 
 	 	try_variant_get(JSONFIELD, '$["KKBER"]', 'STRING') AS `KKBER`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_FIM_EV_T001') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_FIM_EV_T001') }})
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY BUKRS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
	SELECT 
		`BUKRS`, 
 	 	`BUTXT`, 
 	 	`LAND1`, 
 	 	`WAERS`, 
 	 	`SPRAS`, 
 	 	`KTOPL`, 
 	 	`PERIV`, 
 	 	`KKBER`, 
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
 	 	CAST(`BUTXT` AS NVARCHAR) AS `BUTXT`, 
 	 	CAST(`LAND1` AS NVARCHAR) AS `LAND1`, 
 	 	CAST(`WAERS` AS NVARCHAR) AS `WAERS`, 
 	 	CAST(`SPRAS` AS NVARCHAR) AS `SPRAS`, 
 	 	CAST(`KTOPL` AS NVARCHAR) AS `KTOPL`, 
 	 	CAST(`PERIV` AS NVARCHAR) AS `PERIV`, 
 	 	CAST(`KKBER` AS NVARCHAR) AS `KKBER`, 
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