/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_FIM_EV_TABW',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["BWASL"]', 'STRING') AS `BWASL`, 
 	 	try_variant_get(JSONFIELD, '$["BWAGRP"]', 'STRING') AS `BWAGRP`, 
 	 	try_variant_get(JSONFIELD, '$["XVERGA"]', 'STRING') AS `XVERGA`, 
 	 	try_variant_get(JSONFIELD, '$["XAKTIV"]', 'STRING') AS `XAKTIV`, 
 	 	try_variant_get(JSONFIELD, '$["XDEAKT"]', 'STRING') AS `XDEAKT`, 
 	 	try_variant_get(JSONFIELD, '$["XABGMM"]', 'STRING') AS `XABGMM`, 
 	 	try_variant_get(JSONFIELD, '$["XERLOS"]', 'STRING') AS `XERLOS`, 
 	 	try_variant_get(JSONFIELD, '$["XAVERB"]', 'STRING') AS `XAVERB`, 
 	 	try_variant_get(JSONFIELD, '$["XABUCH"]', 'STRING') AS `XABUCH`, 
 	 	try_variant_get(JSONFIELD, '$["BWAKON"]', 'STRING') AS `BWAKON`, 
 	 	try_variant_get(JSONFIELD, '$["XPRJKT"]', 'STRING') AS `XPRJKT`, 
 	 	try_variant_get(JSONFIELD, '$["ANSHKZ"]', 'STRING') AS `ANSHKZ`, 
 	 	try_variant_get(JSONFIELD, '$["BWASLG"]', 'STRING') AS `BWASLG`, 
 	 	try_variant_get(JSONFIELD, '$["BLART"]', 'STRING') AS `BLART`, 
 	 	try_variant_get(JSONFIELD, '$["XABINV"]', 'STRING') AS `XABINV`, 
 	 	try_variant_get(JSONFIELD, '$["BWASLN"]', 'STRING') AS `BWASLN`, 
 	 	try_variant_get(JSONFIELD, '$["GITTGR"]', 'STRING') AS `GITTGR`, 
 	 	try_variant_get(JSONFIELD, '$["XABGWG"]', 'STRING') AS `XABGWG`, 
 	 	try_variant_get(JSONFIELD, '$["XABIMM"]', 'STRING') AS `XABIMM`, 
 	 	try_variant_get(JSONFIELD, '$["XUSBWA"]', 'STRING') AS `XUSBWA`, 
 	 	try_variant_get(JSONFIELD, '$["XUMBHI"]', 'STRING') AS `XUMBHI`, 
 	 	try_variant_get(JSONFIELD, '$["XIFREL"]', 'STRING') AS `XIFREL`, 
 	 	try_variant_get(JSONFIELD, '$["XCOOBJ"]', 'STRING') AS `XCOOBJ`, 
 	 	try_variant_get(JSONFIELD, '$["XCOPSP"]', 'STRING') AS `XCOPSP`, 
 	 	try_variant_get(JSONFIELD, '$["XAVERBN"]', 'STRING') AS `XAVERBN`, 
 	 	try_variant_get(JSONFIELD, '$["XZUGBR"]', 'STRING') AS `XZUGBR`, 
 	 	try_variant_get(JSONFIELD, '$["XUMJA"]', 'STRING') AS `XUMJA`, 
 	 	try_variant_get(JSONFIELD, '$["RSN_CODE"]', 'STRING') AS `RSN_CODE`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_FIM_EV_TABW') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_FIM_EV_TABW') }})
	),
	
	transform_data as (
	SELECT 
		`BWASL`, 
 	 	`BWAGRP`, 
 	 	`XVERGA`, 
 	 	`XAKTIV`, 
 	 	`XDEAKT`, 
 	 	`XABGMM`, 
 	 	`XERLOS`, 
 	 	`XAVERB`, 
 	 	`XABUCH`, 
 	 	`BWAKON`, 
 	 	`XPRJKT`, 
 	 	`ANSHKZ`, 
 	 	`BWASLG`, 
 	 	`BLART`, 
 	 	`XABINV`, 
 	 	`BWASLN`, 
 	 	`GITTGR`, 
 	 	`XABGWG`, 
 	 	`XABIMM`, 
 	 	`XUSBWA`, 
 	 	`XUMBHI`, 
 	 	`XIFREL`, 
 	 	`XCOOBJ`, 
 	 	`XCOPSP`, 
 	 	`XAVERBN`, 
 	 	`XZUGBR`, 
 	 	`XUMJA`, 
 	 	`RSN_CODE`, 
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
		CAST(`BWASL` AS NVARCHAR) AS `BWASL`, 
 	 	CAST(`BWAGRP` AS NVARCHAR) AS `BWAGRP`, 
 	 	CAST(`XVERGA` AS NVARCHAR) AS `XVERGA`, 
 	 	CAST(`XAKTIV` AS NVARCHAR) AS `XAKTIV`, 
 	 	CAST(`XDEAKT` AS NVARCHAR) AS `XDEAKT`, 
 	 	CAST(`XABGMM` AS NVARCHAR) AS `XABGMM`, 
 	 	CAST(`XERLOS` AS NVARCHAR) AS `XERLOS`, 
 	 	CAST(`XAVERB` AS NVARCHAR) AS `XAVERB`, 
 	 	CAST(`XABUCH` AS NVARCHAR) AS `XABUCH`, 
 	 	CAST(`BWAKON` AS NVARCHAR) AS `BWAKON`, 
 	 	CAST(`XPRJKT` AS NVARCHAR) AS `XPRJKT`, 
 	 	CAST(`ANSHKZ` AS NVARCHAR) AS `ANSHKZ`, 
 	 	CAST(`BWASLG` AS NVARCHAR) AS `BWASLG`, 
 	 	CAST(`BLART` AS NVARCHAR) AS `BLART`, 
 	 	CAST(`XABINV` AS NVARCHAR) AS `XABINV`, 
 	 	CAST(`BWASLN` AS NVARCHAR) AS `BWASLN`, 
 	 	CAST(`GITTGR` AS NVARCHAR) AS `GITTGR`, 
 	 	CAST(`XABGWG` AS NVARCHAR) AS `XABGWG`, 
 	 	CAST(`XABIMM` AS NVARCHAR) AS `XABIMM`, 
 	 	CAST(`XUSBWA` AS NVARCHAR) AS `XUSBWA`, 
 	 	CAST(`XUMBHI` AS NVARCHAR) AS `XUMBHI`, 
 	 	CAST(`XIFREL` AS NVARCHAR) AS `XIFREL`, 
 	 	CAST(`XCOOBJ` AS NVARCHAR) AS `XCOOBJ`, 
 	 	CAST(`XCOPSP` AS NVARCHAR) AS `XCOPSP`, 
 	 	CAST(`XAVERBN` AS NVARCHAR) AS `XAVERBN`, 
 	 	CAST(`XZUGBR` AS NVARCHAR) AS `XZUGBR`, 
 	 	CAST(`XUMJA` AS NVARCHAR) AS `XUMJA`, 
 	 	CAST(`RSN_CODE` AS NVARCHAR) AS `RSN_CODE`, 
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