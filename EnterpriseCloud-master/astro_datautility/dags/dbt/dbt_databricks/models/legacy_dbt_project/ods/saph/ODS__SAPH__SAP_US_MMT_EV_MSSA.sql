/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='SAP_US_MMT_EV_MSSA',
    	  unique_key = ['MATNR',
    'WERKS',
    'SOBKZ',
    'VBELN',
    'POSNR'],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`, 
 	 	try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS `WAERS`, 
 	 	try_variant_get(JSONFIELD, '$["PERIV"]', 'STRING') AS `PERIV`, 
 	 	try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS `MATNR`, 
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`, 
 	 	try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING') AS `SOBKZ`, 
 	 	try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING') AS `VBELN`, 
 	 	try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING') AS `POSNR`, 
 	 	try_variant_get(JSONFIELD, '$["LFGJA"]', 'STRING') AS `LFGJA`, 
 	 	try_variant_get(JSONFIELD, '$["LFMON"]', 'STRING') AS `LFMON`, 
 	 	try_variant_get(JSONFIELD, '$["SALAB"]', 'STRING') AS `SALAB`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS"]', 'STRING') AS `MEINS`, 
 	 	try_variant_get(JSONFIELD, '$["SAINS"]', 'STRING') AS `SAINS`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS001"]', 'STRING') AS `MEINS001`, 
 	 	try_variant_get(JSONFIELD, '$["SASPE"]', 'STRING') AS `SASPE`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS002"]', 'STRING') AS `MEINS002`, 
 	 	try_variant_get(JSONFIELD, '$["SAEIN"]', 'STRING') AS `SAEIN`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS003"]', 'STRING') AS `MEINS003`, 
 	 	try_variant_get(JSONFIELD, '$["ERSDA"]', 'STRING') AS `ERSDA`, 
 	 	try_variant_get(JSONFIELD, '$["KZBWS"]', 'STRING') AS `KZBWS`, 
 	 	try_variant_get(JSONFIELD, '$["SATRA"]', 'STRING') AS `SATRA`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS004"]', 'STRING') AS `MEINS004`, 
 	 	try_variant_get(JSONFIELD, '$["SARUE"]', 'STRING') AS `SARUE`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS005"]', 'STRING') AS `MEINS005`, 
 	 	try_variant_get(JSONFIELD, '$["ZFPDT"]', 'STRING') AS `ZFPDT`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_US_MMT_EV_MSSA') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING'),try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING'),try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING'),try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),
	
	transform_data as (
	SELECT 
		`BUKRS`, 
 	 	`WAERS`, 
 	 	`PERIV`, 
 	 	`MATNR`, 
 	 	`WERKS`, 
 	 	`SOBKZ`, 
 	 	`VBELN`, 
 	 	`POSNR`, 
 	 	`LFGJA`, 
 	 	`LFMON`, 
 	 	`SALAB`, 
 	 	`MEINS`, 
 	 	`SAINS`, 
 	 	`MEINS001`, 
 	 	`SASPE`, 
 	 	`MEINS002`, 
 	 	`SAEIN`, 
 	 	`MEINS003`, 
 	 	`ERSDA`, 
 	 	`KZBWS`, 
 	 	`SATRA`, 
 	 	`MEINS004`, 
 	 	`SARUE`, 
 	 	`MEINS005`, 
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
		CAST(`BUKRS` AS NVARCHAR) AS `BUKRS`, 
 	 	CAST(`WAERS` AS NVARCHAR) AS `WAERS`, 
 	 	CAST(`PERIV` AS NVARCHAR) AS `PERIV`, 
 	 	CAST(`MATNR` AS NVARCHAR) AS `MATNR`, 
 	 	CAST(`WERKS` AS NVARCHAR) AS `WERKS`, 
 	 	CAST(`SOBKZ` AS NVARCHAR) AS `SOBKZ`, 
 	 	CAST(`VBELN` AS NVARCHAR) AS `VBELN`, 
 	 	CAST(`POSNR` AS VARCHAR) AS `POSNR`, 
 	 	CAST(`LFGJA` AS VARCHAR) AS `LFGJA`, 
 	 	CAST(`LFMON` AS VARCHAR) AS `LFMON`, 
 	 	CAST(`SALAB` AS DOUBLE) AS `SALAB`, 
 	 	CAST(`MEINS` AS NVARCHAR) AS `MEINS`, 
 	 	CAST(`SAINS` AS DOUBLE) AS `SAINS`, 
 	 	CAST(`MEINS001` AS NVARCHAR) AS `MEINS001`, 
 	 	CAST(`SASPE` AS DOUBLE) AS `SASPE`, 
 	 	CAST(`MEINS002` AS NVARCHAR) AS `MEINS002`, 
 	 	CAST(`SAEIN` AS DOUBLE) AS `SAEIN`, 
 	 	CAST(`MEINS003` AS NVARCHAR) AS `MEINS003`, 
 	 	CAST(`ERSDA` AS TIMESTAMP) AS `ERSDA`, 
 	 	CAST(`KZBWS` AS NVARCHAR) AS `KZBWS`, 
 	 	CAST(`SATRA` AS DOUBLE) AS `SATRA`, 
 	 	CAST(`MEINS004` AS NVARCHAR) AS `MEINS004`, 
 	 	CAST(`SARUE` AS NVARCHAR) AS `SARUE`, 
 	 	CAST(`MEINS005` AS NVARCHAR) AS `MEINS005`, 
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