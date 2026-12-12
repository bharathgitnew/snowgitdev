/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPH_SAP_ZZM_EV_T005T',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["SPRAS"]', 'STRING') AS `SPRAS`, 
 	 	try_variant_get(JSONFIELD, '$["LAND1"]', 'STRING') AS `LAND1`, 
 	 	try_variant_get(JSONFIELD, '$["LANDX"]', 'STRING') AS `LANDX`, 
 	 	try_variant_get(JSONFIELD, '$["NATIO"]', 'STRING') AS `NATIO`, 
 	 	try_variant_get(JSONFIELD, '$["LANDX50"]', 'STRING') AS `LANDX50`, 
 	 	try_variant_get(JSONFIELD, '$["NATIO50"]', 'STRING') AS `NATIO50`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_ZZM_EV_T005T') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_ZZM_EV_T005T') }})

	QUALIFY ROW_NUMBER() OVER ( PARTITION BY LAND1, SPRAS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
	SELECT 
		`SPRAS`, 
 	 	`LAND1`, 
 	 	`LANDX`, 
 	 	`NATIO`, 
 	 	`LANDX50`, 
 	 	`NATIO50`, 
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
 	 	CAST(`LAND1` AS NVARCHAR) AS `LAND1`, 
 	 	CAST(`LANDX` AS NVARCHAR) AS `LANDX`, 
 	 	CAST(`NATIO` AS NVARCHAR) AS `NATIO`, 
 	 	CAST(`LANDX50` AS NVARCHAR) AS `LANDX50`, 
 	 	CAST(`NATIO50` AS NVARCHAR) AS `NATIO50`, 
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

