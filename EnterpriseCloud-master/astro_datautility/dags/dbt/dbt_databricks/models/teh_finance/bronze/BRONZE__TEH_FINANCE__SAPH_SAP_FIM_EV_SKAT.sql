/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPH_SAP_FIM_EV_SKAT',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["SPRAS"]', 'STRING') AS `SPRAS`, 
 	 	try_variant_get(JSONFIELD, '$["KTOPL"]', 'STRING') AS `KTOPL`, 
 	 	try_variant_get(JSONFIELD, '$["SAKNR"]', 'STRING') AS `SAKNR`, 
 	 	try_variant_get(JSONFIELD, '$["TXT20"]', 'STRING') AS `TXT20`, 
 	 	try_variant_get(JSONFIELD, '$["TXT50"]', 'STRING') AS `TXT50`, 
 	 	try_variant_get(JSONFIELD, '$["MCOD1"]', 'STRING') AS `MCOD1`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_FIM_EV_SKAT') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_FIM_EV_SKAT') }})

	QUALIFY ROW_NUMBER() OVER ( PARTITION BY KTOPL, SAKNR, SPRAS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
	SELECT 
		`SPRAS`, 
 	 	`KTOPL`, 
 	 	`SAKNR`, 
 	 	`TXT20`, 
 	 	`TXT50`, 
 	 	`MCOD1`, 
 	 	`DELFLAG`, 
 	 	`CDCHANGENR`, 
 	 	`PSL_INSDATE`, 
 	 	`PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH -- Adds column to table on full refresh.
	from source_data
	),
	
	type_data as (
	SELECT
		CAST(`SPRAS` AS NVARCHAR) AS `SPRAS`, 
 	 	CAST(`KTOPL` AS NVARCHAR) AS `KTOPL`, 
 	 	CAST(`SAKNR` AS NVARCHAR) AS `SAKNR`, 
 	 	CAST(`TXT20` AS NVARCHAR) AS `TXT20`, 
 	 	CAST(`TXT50` AS NVARCHAR) AS `TXT50`, 
 	 	CAST(`MCOD1` AS NVARCHAR) AS `MCOD1`, 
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

