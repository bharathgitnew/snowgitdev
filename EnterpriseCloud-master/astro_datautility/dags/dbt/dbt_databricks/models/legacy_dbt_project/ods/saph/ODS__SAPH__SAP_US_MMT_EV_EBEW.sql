/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='SAP_US_MMT_EV_EBEW',
    	  unique_key = ['MATNR',
    'BWKEY',
    'BWTAR',
    'SOBKZ',
    'VBELN',
    'POSNR'],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS `MATNR`, 
 	 	try_variant_get(JSONFIELD, '$["BWKEY"]', 'STRING') AS `BWKEY`, 
 	 	try_variant_get(JSONFIELD, '$["BWTAR"]', 'STRING') AS `BWTAR`, 
 	 	try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING') AS `SOBKZ`, 
 	 	try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING') AS `VBELN`, 
 	 	try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING') AS `POSNR`, 
 	 	try_variant_get(JSONFIELD, '$["LBKUM"]', 'STRING') AS `LBKUM`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS"]', 'STRING') AS `MEINS`, 
 	 	try_variant_get(JSONFIELD, '$["SALK3"]', 'STRING') AS `SALK3`, 
 	 	try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS `WAERS`, 
 	 	try_variant_get(JSONFIELD, '$["VPRSV"]', 'STRING') AS `VPRSV`, 
 	 	try_variant_get(JSONFIELD, '$["VERPR"]', 'STRING') AS `VERPR`, 
 	 	try_variant_get(JSONFIELD, '$["WAERS001"]', 'STRING') AS `WAERS001`, 
 	 	try_variant_get(JSONFIELD, '$["STPRS"]', 'STRING') AS `STPRS`, 
 	 	try_variant_get(JSONFIELD, '$["WAERS002"]', 'STRING') AS `WAERS002`, 
 	 	try_variant_get(JSONFIELD, '$["PEINH"]', 'STRING') AS `PEINH`, 
 	 	try_variant_get(JSONFIELD, '$["BKLAS"]', 'STRING') AS `BKLAS`, 
 	 	try_variant_get(JSONFIELD, '$["LFGJA"]', 'STRING') AS `LFGJA`, 
 	 	try_variant_get(JSONFIELD, '$["LFMON"]', 'STRING') AS `LFMON`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS001"]', 'STRING') AS `MEINS001`, 
 	 	try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`, 
 	 	try_variant_get(JSONFIELD, '$["WAERS003"]', 'STRING') AS `WAERS003`, 
 	 	try_variant_get(JSONFIELD, '$["ZFPDT"]', 'STRING') AS `ZFPDT`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_US_MMT_EV_EBEW') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["BWKEY"]', 'STRING'),try_variant_get(JSONFIELD, '$["BWTAR"]', 'STRING'),try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING'),try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING'),try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),
	
	transform_data as (
	SELECT 
		`MATNR`, 
 	 	`BWKEY`, 
 	 	`BWTAR`, 
 	 	`SOBKZ`, 
 	 	`VBELN`, 
 	 	`POSNR`, 
 	 	`LBKUM`, 
 	 	`MEINS`, 
 	 	`SALK3`, 
 	 	`WAERS`, 
 	 	`VPRSV`, 
 	 	`VERPR`, 
 	 	`WAERS001`, 
 	 	`STPRS`, 
 	 	`WAERS002`, 
 	 	`PEINH`, 
 	 	`BKLAS`, 
 	 	`LFGJA`, 
 	 	`LFMON`, 
 	 	`MEINS001`, 
 	 	`BUKRS`, 
 	 	`WAERS003`, 
 	 	`ZFPDT`, 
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
		CAST(`MATNR` AS NVARCHAR) AS `MATNR`, 
 	 	CAST(`BWKEY` AS NVARCHAR) AS `BWKEY`, 
 	 	CAST(`BWTAR` AS NVARCHAR) AS `BWTAR`, 
 	 	CAST(`SOBKZ` AS NVARCHAR) AS `SOBKZ`, 
 	 	CAST(`VBELN` AS NVARCHAR) AS `VBELN`, 
 	 	CAST(`POSNR` AS VARCHAR) AS `POSNR`, 
 	 	CAST(`LBKUM` AS DOUBLE) AS `LBKUM`, 
 	 	CAST(`MEINS` AS NVARCHAR) AS `MEINS`, 
 	 	CAST(`SALK3` AS DOUBLE) AS `SALK3`, 
 	 	CAST(`WAERS` AS NVARCHAR) AS `WAERS`, 
 	 	CAST(`VPRSV` AS NVARCHAR) AS `VPRSV`, 
 	 	CAST(`VERPR` AS DOUBLE) AS `VERPR`, 
 	 	CAST(`WAERS001` AS NVARCHAR) AS `WAERS001`, 
 	 	CAST(`STPRS` AS DOUBLE) AS `STPRS`, 
 	 	CAST(`WAERS002` AS NVARCHAR) AS `WAERS002`, 
 	 	CAST(`PEINH` AS DOUBLE) AS `PEINH`, 
 	 	CAST(`BKLAS` AS NVARCHAR) AS `BKLAS`, 
 	 	CAST(`LFGJA` AS VARCHAR) AS `LFGJA`, 
 	 	CAST(`LFMON` AS VARCHAR) AS `LFMON`, 
 	 	CAST(`MEINS001` AS NVARCHAR) AS `MEINS001`, 
 	 	CAST(`BUKRS` AS NVARCHAR) AS `BUKRS`, 
 	 	CAST(`WAERS003` AS NVARCHAR) AS `WAERS003`, 
 	 	CAST(`ZFPDT` AS TIMESTAMP) AS `ZFPDT`, 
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