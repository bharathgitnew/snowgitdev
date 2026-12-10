/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_FIM_EV_SKA1',
    	  unique_key = [''],
    	  transient=false	,
	  enabled=false
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["KTOPL"]', 'STRING') AS `KTOPL`, 
 	 	try_variant_get(JSONFIELD, '$["SAKNR"]', 'STRING') AS `SAKNR`, 
 	 	try_variant_get(JSONFIELD, '$["SAKAN"]', 'STRING') AS `SAKAN`, 
 	 	try_variant_get(JSONFIELD, '$["BILKT"]', 'STRING') AS `BILKT`, 
 	 	try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS `ERDAT`, 
 	 	try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS `ERNAM`, 
 	 	try_variant_get(JSONFIELD, '$["XBILK"]', 'STRING') AS `XBILK`, 
 	 	try_variant_get(JSONFIELD, '$["GVTYP"]', 'STRING') AS `GVTYP`, 
 	 	try_variant_get(JSONFIELD, '$["KTOKS"]', 'STRING') AS `KTOKS`, 
 	 	try_variant_get(JSONFIELD, '$["XLOEV"]', 'STRING') AS `XLOEV`, 
 	 	try_variant_get(JSONFIELD, '$["XSPEA"]', 'STRING') AS `XSPEA`, 
 	 	try_variant_get(JSONFIELD, '$["XSPEB"]', 'STRING') AS `XSPEB`, 
 	 	try_variant_get(JSONFIELD, '$["XSPEP"]', 'STRING') AS `XSPEP`, 
 	 	try_variant_get(JSONFIELD, '$["MCOD1"]', 'STRING') AS `MCOD1`, 
 	 	try_variant_get(JSONFIELD, '$["GLACCOUNT_TYPE"]', 'STRING') AS `GLACCOUNT_TYPE`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_FIM_EV_SKA1') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_FIM_EV_SKA1') }})
	),
	
	transform_data as (
	SELECT 
		`KTOPL`, 
 	 	`SAKNR`, 
 	 	`SAKAN`, 
 	 	`BILKT`, 
 	 	`ERDAT`, 
 	 	`ERNAM`, 
 	 	`XBILK`, 
 	 	`GVTYP`, 
 	 	`KTOKS`, 
 	 	`XLOEV`, 
 	 	`XSPEA`, 
 	 	`XSPEB`, 
 	 	`XSPEP`, 
 	 	`MCOD1`, 
 	 	`GLACCOUNT_TYPE`, 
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
		CAST(`KTOPL` AS NVARCHAR) AS `KTOPL`, 
 	 	CAST(`SAKNR` AS NVARCHAR) AS `SAKNR`, 
 	 	CAST(`SAKAN` AS NVARCHAR) AS `SAKAN`, 
 	 	CAST(`BILKT` AS NVARCHAR) AS `BILKT`, 
 	 	CAST(`ERDAT` AS TIMESTAMP) AS `ERDAT`, 
 	 	CAST(`ERNAM` AS NVARCHAR) AS `ERNAM`, 
 	 	CAST(`XBILK` AS NVARCHAR) AS `XBILK`, 
 	 	CAST(`GVTYP` AS NVARCHAR) AS `GVTYP`, 
 	 	CAST(`KTOKS` AS NVARCHAR) AS `KTOKS`, 
 	 	CAST(`XLOEV` AS NVARCHAR) AS `XLOEV`, 
 	 	CAST(`XSPEA` AS NVARCHAR) AS `XSPEA`, 
 	 	CAST(`XSPEB` AS NVARCHAR) AS `XSPEB`, 
 	 	CAST(`XSPEP` AS NVARCHAR) AS `XSPEP`, 
 	 	CAST(`MCOD1` AS NVARCHAR) AS `MCOD1`, 
 	 	CAST(`GLACCOUNT_TYPE` AS NVARCHAR) AS `GLACCOUNT_TYPE`, 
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