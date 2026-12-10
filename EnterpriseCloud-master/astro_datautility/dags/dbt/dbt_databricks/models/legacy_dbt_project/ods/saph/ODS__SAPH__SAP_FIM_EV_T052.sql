/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_FIM_EV_T052',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["ZTERM"]', 'STRING') AS `ZTERM`, 
 	 	try_variant_get(JSONFIELD, '$["ZTAGG"]', 'STRING') AS `ZTAGG`, 
 	 	try_variant_get(JSONFIELD, '$["ZDART"]', 'STRING') AS `ZDART`, 
 	 	try_variant_get(JSONFIELD, '$["ZFAEL"]', 'STRING') AS `ZFAEL`, 
 	 	try_variant_get(JSONFIELD, '$["ZMONA"]', 'STRING') AS `ZMONA`, 
 	 	try_variant_get(JSONFIELD, '$["ZTAG1"]', 'STRING') AS `ZTAG1`, 
 	 	try_variant_get(JSONFIELD, '$["ZPRZ1"]', 'STRING') AS `ZPRZ1`, 
 	 	try_variant_get(JSONFIELD, '$["ZTAG2"]', 'STRING') AS `ZTAG2`, 
 	 	try_variant_get(JSONFIELD, '$["ZPRZ2"]', 'STRING') AS `ZPRZ2`, 
 	 	try_variant_get(JSONFIELD, '$["ZTAG3"]', 'STRING') AS `ZTAG3`, 
 	 	try_variant_get(JSONFIELD, '$["ZSTG1"]', 'STRING') AS `ZSTG1`, 
 	 	try_variant_get(JSONFIELD, '$["ZSMN1"]', 'STRING') AS `ZSMN1`, 
 	 	try_variant_get(JSONFIELD, '$["ZSTG2"]', 'STRING') AS `ZSTG2`, 
 	 	try_variant_get(JSONFIELD, '$["ZSMN2"]', 'STRING') AS `ZSMN2`, 
 	 	try_variant_get(JSONFIELD, '$["ZSTG3"]', 'STRING') AS `ZSTG3`, 
 	 	try_variant_get(JSONFIELD, '$["ZSMN3"]', 'STRING') AS `ZSMN3`, 
 	 	try_variant_get(JSONFIELD, '$["XZBRV"]', 'STRING') AS `XZBRV`, 
 	 	try_variant_get(JSONFIELD, '$["ZSCHF"]', 'STRING') AS `ZSCHF`, 
 	 	try_variant_get(JSONFIELD, '$["XCHPB"]', 'STRING') AS `XCHPB`, 
 	 	try_variant_get(JSONFIELD, '$["TXN08"]', 'STRING') AS `TXN08`, 
 	 	try_variant_get(JSONFIELD, '$["ZLSCH"]', 'STRING') AS `ZLSCH`, 
 	 	try_variant_get(JSONFIELD, '$["XCHPM"]', 'STRING') AS `XCHPM`, 
 	 	try_variant_get(JSONFIELD, '$["KOART"]', 'STRING') AS `KOART`, 
 	 	try_variant_get(JSONFIELD, '$["XSPLT"]', 'STRING') AS `XSPLT`, 
 	 	try_variant_get(JSONFIELD, '$["XSCRC"]', 'STRING') AS `XSCRC`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_FIM_EV_T052') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_FIM_EV_T052') }})
	),
	
	transform_data as (
	SELECT 
		`ZTERM`, 
 	 	`ZTAGG`, 
 	 	`ZDART`, 
 	 	`ZFAEL`, 
 	 	`ZMONA`, 
 	 	`ZTAG1`, 
 	 	`ZPRZ1`, 
 	 	`ZTAG2`, 
 	 	`ZPRZ2`, 
 	 	`ZTAG3`, 
 	 	`ZSTG1`, 
 	 	`ZSMN1`, 
 	 	`ZSTG2`, 
 	 	`ZSMN2`, 
 	 	`ZSTG3`, 
 	 	`ZSMN3`, 
 	 	`XZBRV`, 
 	 	`ZSCHF`, 
 	 	`XCHPB`, 
 	 	`TXN08`, 
 	 	`ZLSCH`, 
 	 	`XCHPM`, 
 	 	`KOART`, 
 	 	`XSPLT`, 
 	 	`XSCRC`, 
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
		CAST(`ZTERM` AS NVARCHAR) AS `ZTERM`, 
 	 	CAST(`ZTAGG` AS VARCHAR) AS `ZTAGG`, 
 	 	CAST(`ZDART` AS NVARCHAR) AS `ZDART`, 
 	 	CAST(`ZFAEL` AS VARCHAR) AS `ZFAEL`, 
 	 	CAST(`ZMONA` AS VARCHAR) AS `ZMONA`, 
 	 	CAST(`ZTAG1` AS VARCHAR) AS `ZTAG1`, 
 	 	CAST(`ZPRZ1` AS DOUBLE) AS `ZPRZ1`, 
 	 	CAST(`ZTAG2` AS VARCHAR) AS `ZTAG2`, 
 	 	CAST(`ZPRZ2` AS DOUBLE) AS `ZPRZ2`, 
 	 	CAST(`ZTAG3` AS VARCHAR) AS `ZTAG3`, 
 	 	CAST(`ZSTG1` AS VARCHAR) AS `ZSTG1`, 
 	 	CAST(`ZSMN1` AS VARCHAR) AS `ZSMN1`, 
 	 	CAST(`ZSTG2` AS VARCHAR) AS `ZSTG2`, 
 	 	CAST(`ZSMN2` AS VARCHAR) AS `ZSMN2`, 
 	 	CAST(`ZSTG3` AS VARCHAR) AS `ZSTG3`, 
 	 	CAST(`ZSMN3` AS VARCHAR) AS `ZSMN3`, 
 	 	CAST(`XZBRV` AS NVARCHAR) AS `XZBRV`, 
 	 	CAST(`ZSCHF` AS NVARCHAR) AS `ZSCHF`, 
 	 	CAST(`XCHPB` AS NVARCHAR) AS `XCHPB`, 
 	 	CAST(`TXN08` AS NVARCHAR) AS `TXN08`, 
 	 	CAST(`ZLSCH` AS NVARCHAR) AS `ZLSCH`, 
 	 	CAST(`XCHPM` AS NVARCHAR) AS `XCHPM`, 
 	 	CAST(`KOART` AS NVARCHAR) AS `KOART`, 
 	 	CAST(`XSPLT` AS NVARCHAR) AS `XSPLT`, 
 	 	CAST(`XSCRC` AS NVARCHAR) AS `XSCRC`, 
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