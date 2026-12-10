/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='SAP_US_MMT_EV_MSKA',
    	  unique_key = ['MATNR',
    'WERKS',
    'LGORT',
    'CHARG',
    'SOBKZ',
    'VBELN',
    'POSNR'],
    	  transient=false	,
	  enabled=false
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS `MATNR`, 
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`, 
 	 	try_variant_get(JSONFIELD, '$["LGORT"]', 'STRING') AS `LGORT`, 
 	 	COALESCE(try_variant_get(JSONFIELD, '$["CHARG"]', 'STRING'), 'null-val') AS `CHARG`, 
 	 	try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING') AS `SOBKZ`, 
 	 	try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING') AS `VBELN`, 
 	 	try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING') AS `POSNR`, 
 	 	try_variant_get(JSONFIELD, '$["LFGJA"]', 'STRING') AS `LFGJA`, 
 	 	try_variant_get(JSONFIELD, '$["LFMON"]', 'STRING') AS `LFMON`, 
 	 	try_variant_get(JSONFIELD, '$["KALAB"]', 'STRING') AS `KALAB`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS"]', 'STRING') AS `MEINS`, 
 	 	try_variant_get(JSONFIELD, '$["KAINS"]', 'STRING') AS `KAINS`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS001"]', 'STRING') AS `MEINS001`, 
 	 	try_variant_get(JSONFIELD, '$["KASPE"]', 'STRING') AS `KASPE`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS002"]', 'STRING') AS `MEINS002`, 
 	 	try_variant_get(JSONFIELD, '$["KAEIN"]', 'STRING') AS `KAEIN`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS003"]', 'STRING') AS `MEINS003`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS004"]', 'STRING') AS `MEINS004`, 
 	 	try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`, 
 	 	try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS `WAERS`, 
 	 	try_variant_get(JSONFIELD, '$["ZFPDT"]', 'STRING') AS `ZFPDT`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_US_MMT_EV_MSKA') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING'),try_variant_get(JSONFIELD, '$["LGORT"]', 'STRING'),try_variant_get(JSONFIELD, '$["CHARG"]', 'STRING'),try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING'),try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING'),try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),
	
	transform_data as (
	SELECT 
		`MATNR`, 
 	 	`WERKS`, 
 	 	`LGORT`, 
 	 	`CHARG`, 
 	 	`SOBKZ`, 
 	 	`VBELN`, 
 	 	`POSNR`, 
 	 	`LFGJA`, 
 	 	`LFMON`, 
 	 	`KALAB`, 
 	 	`MEINS`, 
 	 	`KAINS`, 
 	 	`MEINS001`, 
 	 	`KASPE`, 
 	 	`MEINS002`, 
 	 	`KAEIN`, 
 	 	`MEINS003`, 
 	 	`MEINS004`, 
 	 	`BUKRS`, 
 	 	`WAERS`, 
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
 	 	CAST(`WERKS` AS NVARCHAR) AS `WERKS`, 
 	 	CAST(`LGORT` AS NVARCHAR) AS `LGORT`, 
 	 	CAST(`CHARG` AS NVARCHAR) AS `CHARG`, 
 	 	CAST(`SOBKZ` AS NVARCHAR) AS `SOBKZ`, 
 	 	CAST(`VBELN` AS NVARCHAR) AS `VBELN`, 
 	 	CAST(`POSNR` AS VARCHAR) AS `POSNR`, 
 	 	CAST(`LFGJA` AS VARCHAR) AS `LFGJA`, 
 	 	CAST(`LFMON` AS VARCHAR) AS `LFMON`, 
 	 	CAST(`KALAB` AS DOUBLE) AS `KALAB`, 
 	 	CAST(`MEINS` AS NVARCHAR) AS `MEINS`, 
 	 	CAST(`KAINS` AS DOUBLE) AS `KAINS`, 
 	 	CAST(`MEINS001` AS NVARCHAR) AS `MEINS001`, 
 	 	CAST(`KASPE` AS DOUBLE) AS `KASPE`, 
 	 	CAST(`MEINS002` AS NVARCHAR) AS `MEINS002`, 
 	 	CAST(`KAEIN` AS DOUBLE) AS `KAEIN`, 
 	 	CAST(`MEINS003` AS NVARCHAR) AS `MEINS003`, 
 	 	CAST(`MEINS004` AS NVARCHAR) AS `MEINS004`, 
 	 	CAST(`BUKRS` AS NVARCHAR) AS `BUKRS`, 
 	 	CAST(`WAERS` AS NVARCHAR) AS `WAERS`, 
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