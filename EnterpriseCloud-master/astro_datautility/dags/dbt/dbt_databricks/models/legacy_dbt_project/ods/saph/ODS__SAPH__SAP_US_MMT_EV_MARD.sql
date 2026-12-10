

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='merge',
	  alias='SAP_US_MMT_EV_MARD',
	  unique_key = ['MATNR','WERKS','LGORT'],
	  transient=false,
	  enabled=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS `MATNR`,
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`,
 	 	try_variant_get(JSONFIELD, '$["LGORT"]', 'STRING') AS `LGORT`,
 	 	try_variant_get(JSONFIELD, '$["LVORM"]', 'STRING') AS `LVORM`,
 	 	try_variant_get(JSONFIELD, '$["LFGJA"]', 'STRING') AS `LFGJA`,
 	 	try_variant_get(JSONFIELD, '$["LFMON"]', 'STRING') AS `LFMON`,
 	 	try_variant_get(JSONFIELD, '$["LABST"]', 'STRING') AS `LABST`,
 	 	try_variant_get(JSONFIELD, '$["MEINS"]', 'STRING') AS `MEINS`,
 	 	try_variant_get(JSONFIELD, '$["UMLME"]', 'STRING') AS `UMLME`,
 	 	try_variant_get(JSONFIELD, '$["MEINS001"]', 'STRING') AS `MEINS001`,
 	 	try_variant_get(JSONFIELD, '$["INSME"]', 'STRING') AS `INSME`,
 	 	try_variant_get(JSONFIELD, '$["MEINS002"]', 'STRING') AS `MEINS002`,
 	 	try_variant_get(JSONFIELD, '$["EINME"]', 'STRING') AS `EINME`,
 	 	try_variant_get(JSONFIELD, '$["MEINS003"]', 'STRING') AS `MEINS003`,
 	 	try_variant_get(JSONFIELD, '$["SPEME"]', 'STRING') AS `SPEME`,
 	 	try_variant_get(JSONFIELD, '$["MEINS004"]', 'STRING') AS `MEINS004`,
 	 	try_variant_get(JSONFIELD, '$["RETME"]', 'STRING') AS `RETME`,
 	 	try_variant_get(JSONFIELD, '$["MEINS005"]', 'STRING') AS `MEINS005`,
 	 	try_variant_get(JSONFIELD, '$["MEINS006"]', 'STRING') AS `MEINS006`,
 	 	try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`,
 	 	try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS `WAERS`,
 	 	try_variant_get(JSONFIELD, '$["ZFPDT"]', 'STRING') AS `ZFPDT`,
 	 	try_variant_get(JSONFIELD, '$["PSTAT"]', 'STRING') AS `PSTAT`,
 	 	try_variant_get(JSONFIELD, '$["MDJIN"]', 'STRING') AS `MDJIN`,
 	 	try_variant_get(JSONFIELD, '$["ERSDA"]', 'STRING') AS `ERSDA`,
 	 	try_variant_get(JSONFIELD, '$["MDRUE"]', 'STRING') AS `MDRUE`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_US_MMT_EV_MARD') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING'),try_variant_get(JSONFIELD, '$["LGORT"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`MATNR`,
 	 	`WERKS`,
 	 	`LGORT`,
		Case when `LVORM`='X' then 'true' else 'false' end as `LVORM`,
 	 	`LFGJA`,
		LPAD(coalesce(`LFMON`,'', 0),2,'0') as `LFMON`,
 	 	`LABST`,
 	 	`MEINS`,
 	 	`UMLME`,
 	 	`MEINS001`,
 	 	`INSME`,
 	 	`MEINS002`,
 	 	`EINME`,
 	 	`MEINS003`,
 	 	`SPEME`,
 	 	`MEINS004`,
 	 	`RETME`,
 	 	`MEINS005`,
 	 	`MEINS006`,
 	 	`BUKRS`,
 	 	`WAERS`,
 	 	`ZFPDT`,
 	 	`PSTAT`,
		LPAD(coalesce(`MDJIN`,'', 0),4,'0') as `MDJIN`,
		COALESCE(REGEXP_REPLACE(try_to_date(`ERSDA`),'-',''),'') as `ERSDA`,
		Case when `MDRUE`='X' then 'true' else 'false' end as `MDRUE`,
 	 	`DELFLAG`,
 	 	`CDCHANGENR`,
 	 	`PSL_INSDATE`,
 	 	`PSL_UPDDATE`
	from source_data
	),

	type_data as (
	SELECT
		cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
		CAST(`MATNR` AS VARCHAR) AS `MATNR`,
 	 	CAST(`WERKS` AS VARCHAR) AS `WERKS`,
 	 	CAST(`LGORT` AS VARCHAR) AS `LGORT`,
 	 	CAST(`LVORM` AS VARCHAR) AS `LVORM`,
 	 	CAST(`LFGJA` AS VARCHAR) AS `LFGJA`,
 	 	CAST(`LFMON` AS VARCHAR) AS `LFMON`,
 	 	CAST(`LABST` AS DOUBLE) AS `LABST`,
 	 	CAST(`MEINS` AS VARCHAR) AS `MEINS`,
 	 	CAST(`UMLME` AS VARCHAR) AS `UMLME`,
 	 	CAST(`MEINS001` AS VARCHAR) AS `MEINS001`,
 	 	CAST(`INSME` AS VARCHAR) AS `INSME`,
 	 	CAST(`MEINS002` AS VARCHAR) AS `MEINS002`,
 	 	CAST(`EINME` AS VARCHAR) AS `EINME`,
 	 	CAST(`MEINS003` AS VARCHAR) AS `MEINS003`,
 	 	CAST(`SPEME` AS VARCHAR) AS `SPEME`,
 	 	CAST(`MEINS004` AS VARCHAR) AS `MEINS004`,
 	 	CAST(`RETME` AS VARCHAR) AS `RETME`,
 	 	CAST(`MEINS005` AS VARCHAR) AS `MEINS005`,
 	 	CAST(`MEINS006` AS VARCHAR) AS `MEINS006`,
 	 	CAST(`BUKRS` AS VARCHAR) AS `BUKRS`,
 	 	CAST(`WAERS` AS VARCHAR) AS `WAERS`,
 	 	CAST(`ZFPDT` AS TIMESTAMP) AS `ZFPDT`,
 	 	CAST(`PSTAT` AS VARCHAR) AS `PSTAT`,
 	 	CAST(`MDJIN` AS VARCHAR) AS `MDJIN`,
 	 	CAST(`ERSDA` AS VARCHAR) AS `ERSDA`,
 	 	CAST(`MDRUE` AS VARCHAR) AS `MDRUE`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS VARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

