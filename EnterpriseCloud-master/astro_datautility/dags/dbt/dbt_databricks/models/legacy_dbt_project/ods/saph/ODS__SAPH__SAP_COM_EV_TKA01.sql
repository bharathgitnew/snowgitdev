/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_COM_EV_TKA01',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["KOKRS"]', 'STRING') AS `KOKRS`, 
 	 	try_variant_get(JSONFIELD, '$["BEZEI"]', 'STRING') AS `BEZEI`, 
 	 	try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS `WAERS`, 
 	 	try_variant_get(JSONFIELD, '$["KTOPL"]', 'STRING') AS `KTOPL`, 
 	 	try_variant_get(JSONFIELD, '$["LMONA"]', 'STRING') AS `LMONA`, 
 	 	try_variant_get(JSONFIELD, '$["DPRCT"]', 'STRING') AS `DPRCT`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_COM_EV_TKA01') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_COM_EV_TKA01') }})
	),
	
	transform_data as (
	SELECT 
		`KOKRS`, 
 	 	`BEZEI`, 
 	 	`WAERS`, 
 	 	`KTOPL`, 
 	 	`LMONA`, 
 	 	`DPRCT`, 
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
		CAST(`KOKRS` AS NVARCHAR) AS `KOKRS`, 
 	 	CAST(`BEZEI` AS NVARCHAR) AS `BEZEI`, 
 	 	CAST(`WAERS` AS NVARCHAR) AS `WAERS`, 
 	 	CAST(`KTOPL` AS NVARCHAR) AS `KTOPL`, 
 	 	CAST(`LMONA` AS NVARCHAR) AS `LMONA`, 
 	 	CAST(`DPRCT` AS NVARCHAR) AS `DPRCT`, 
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