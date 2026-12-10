/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_MMM_EV_T161',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["BSTYP"]', 'STRING') AS `BSTYP`, 
 	 	try_variant_get(JSONFIELD, '$["BSART"]', 'STRING') AS `BSART`, 
 	 	try_variant_get(JSONFIELD, '$["BSAKZ"]', 'STRING') AS `BSAKZ`, 
 	 	try_variant_get(JSONFIELD, '$["PINCR"]', 'STRING') AS `PINCR`, 
 	 	try_variant_get(JSONFIELD, '$["NUMKI"]', 'STRING') AS `NUMKI`, 
 	 	try_variant_get(JSONFIELD, '$["NUMKE"]', 'STRING') AS `NUMKE`, 
 	 	try_variant_get(JSONFIELD, '$["BREFN"]', 'STRING') AS `BREFN`, 
 	 	try_variant_get(JSONFIELD, '$["REFBA"]', 'STRING') AS `REFBA`, 
 	 	try_variant_get(JSONFIELD, '$["ABVOR"]', 'STRING') AS `ABVOR`, 
 	 	try_variant_get(JSONFIELD, '$["STAFO"]', 'STRING') AS `STAFO`, 
 	 	try_variant_get(JSONFIELD, '$["UPINC"]', 'STRING') AS `UPINC`, 
 	 	try_variant_get(JSONFIELD, '$["STAKO"]', 'STRING') AS `STAKO`, 
 	 	try_variant_get(JSONFIELD, '$["PARGR"]', 'STRING') AS `PARGR`, 
 	 	try_variant_get(JSONFIELD, '$["NUMKA"]', 'STRING') AS `NUMKA`, 
 	 	try_variant_get(JSONFIELD, '$["HITYP"]', 'STRING') AS `HITYP`, 
 	 	try_variant_get(JSONFIELD, '$["LPHIS"]', 'STRING') AS `LPHIS`, 
 	 	try_variant_get(JSONFIELD, '$["GSFRG"]', 'STRING') AS `GSFRG`, 
 	 	try_variant_get(JSONFIELD, '$["VARIANTE"]', 'STRING') AS `VARIANTE`, 
 	 	try_variant_get(JSONFIELD, '$["SHENQ"]', 'STRING') AS `SHENQ`, 
 	 	try_variant_get(JSONFIELD, '$["KZALE"]', 'STRING') AS `KZALE`, 
 	 	try_variant_get(JSONFIELD, '$["ABGEBOT"]', 'STRING') AS `ABGEBOT`, 
 	 	try_variant_get(JSONFIELD, '$["KORNR"]', 'STRING') AS `KORNR`, 
 	 	try_variant_get(JSONFIELD, '$["UMLIF"]', 'STRING') AS `UMLIF`, 
 	 	try_variant_get(JSONFIELD, '$["KOETT"]', 'STRING') AS `KOETT`, 
 	 	try_variant_get(JSONFIELD, '$["AR_OBJECT"]', 'STRING') AS `AR_OBJECT`, 
 	 	try_variant_get(JSONFIELD, '$["KOAKO"]', 'STRING') AS `KOAKO`, 
 	 	try_variant_get(JSONFIELD, '$["TOLSL"]', 'STRING') AS `TOLSL`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_MMM_EV_T161') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_MMM_EV_T161') }})
	),
	
	transform_data as (
	SELECT 
		`BSTYP`, 
 	 	`BSART`, 
 	 	`BSAKZ`, 
 	 	`PINCR`, 
 	 	`NUMKI`, 
 	 	`NUMKE`, 
 	 	`BREFN`, 
 	 	`REFBA`, 
 	 	`ABVOR`, 
 	 	`STAFO`, 
 	 	`UPINC`, 
 	 	`STAKO`, 
 	 	`PARGR`, 
 	 	`NUMKA`, 
 	 	`HITYP`, 
 	 	`LPHIS`, 
 	 	`GSFRG`, 
 	 	`VARIANTE`, 
 	 	`SHENQ`, 
 	 	`KZALE`, 
 	 	`ABGEBOT`, 
 	 	`KORNR`, 
 	 	`UMLIF`, 
 	 	`KOETT`, 
 	 	`AR_OBJECT`, 
 	 	`KOAKO`, 
 	 	`TOLSL`, 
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
		CAST(`BSTYP` AS NVARCHAR) AS `BSTYP`, 
 	 	CAST(`BSART` AS NVARCHAR) AS `BSART`, 
 	 	CAST(`BSAKZ` AS NVARCHAR) AS `BSAKZ`, 
 	 	CAST(`PINCR` AS VARCHAR) AS `PINCR`, 
 	 	CAST(`NUMKI` AS NVARCHAR) AS `NUMKI`, 
 	 	CAST(`NUMKE` AS NVARCHAR) AS `NUMKE`, 
 	 	CAST(`BREFN` AS NVARCHAR) AS `BREFN`, 
 	 	CAST(`REFBA` AS NVARCHAR) AS `REFBA`, 
 	 	CAST(`ABVOR` AS NVARCHAR) AS `ABVOR`, 
 	 	CAST(`STAFO` AS NVARCHAR) AS `STAFO`, 
 	 	CAST(`UPINC` AS VARCHAR) AS `UPINC`, 
 	 	CAST(`STAKO` AS NVARCHAR) AS `STAKO`, 
 	 	CAST(`PARGR` AS NVARCHAR) AS `PARGR`, 
 	 	CAST(`NUMKA` AS NVARCHAR) AS `NUMKA`, 
 	 	CAST(`HITYP` AS NVARCHAR) AS `HITYP`, 
 	 	CAST(`LPHIS` AS NVARCHAR) AS `LPHIS`, 
 	 	CAST(`GSFRG` AS NVARCHAR) AS `GSFRG`, 
 	 	CAST(`VARIANTE` AS NVARCHAR) AS `VARIANTE`, 
 	 	CAST(`SHENQ` AS NVARCHAR) AS `SHENQ`, 
 	 	CAST(`KZALE` AS NVARCHAR) AS `KZALE`, 
 	 	CAST(`ABGEBOT` AS NVARCHAR) AS `ABGEBOT`, 
 	 	CAST(`KORNR` AS NVARCHAR) AS `KORNR`, 
 	 	CAST(`UMLIF` AS NVARCHAR) AS `UMLIF`, 
 	 	CAST(`KOETT` AS NVARCHAR) AS `KOETT`, 
 	 	CAST(`AR_OBJECT` AS NVARCHAR) AS `AR_OBJECT`, 
 	 	CAST(`KOAKO` AS NVARCHAR) AS `KOAKO`, 
 	 	CAST(`TOLSL` AS NVARCHAR) AS `TOLSL`, 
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