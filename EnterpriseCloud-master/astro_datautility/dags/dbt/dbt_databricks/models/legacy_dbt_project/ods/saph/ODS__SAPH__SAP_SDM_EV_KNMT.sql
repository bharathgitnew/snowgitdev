/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='SAP_SDM_EV_KNMT',
    	  unique_key = ['VKORG',
    'VTWEG',
    'KUNNR',
    'MATNR'],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING') AS `VKORG`, 
 	 	try_variant_get(JSONFIELD, '$["VTWEG"]', 'STRING') AS `VTWEG`, 
 	 	try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING') AS `KUNNR`, 
 	 	try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS `MATNR`, 
 	 	try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS `ERNAM`, 
 	 	try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS `ERDAT`, 
 	 	try_variant_get(JSONFIELD, '$["SORTL"]', 'STRING') AS `SORTL`, 
 	 	try_variant_get(JSONFIELD, '$["KDMAT"]', 'STRING') AS `KDMAT`, 
 	 	try_variant_get(JSONFIELD, '$["POSTX"]', 'STRING') AS `POSTX`, 
 	 	try_variant_get(JSONFIELD, '$["LPRIO"]', 'STRING') AS `LPRIO`, 
 	 	try_variant_get(JSONFIELD, '$["MINLF"]', 'STRING') AS `MINLF`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS"]', 'STRING') AS `MEINS`, 
 	 	try_variant_get(JSONFIELD, '$["MEINS001"]', 'STRING') AS `MEINS001`, 
 	 	try_variant_get(JSONFIELD, '$["CHSPL"]', 'STRING') AS `CHSPL`, 
 	 	try_variant_get(JSONFIELD, '$["KZTLF"]', 'STRING') AS `KZTLF`, 
 	 	try_variant_get(JSONFIELD, '$["ANTLF"]', 'STRING') AS `ANTLF`, 
 	 	try_variant_get(JSONFIELD, '$["UNTTO"]', 'STRING') AS `UNTTO`, 
 	 	try_variant_get(JSONFIELD, '$["UEBTO"]', 'STRING') AS `UEBTO`, 
 	 	try_variant_get(JSONFIELD, '$["UEBTK"]', 'STRING') AS `UEBTK`, 
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`, 
 	 	try_variant_get(JSONFIELD, '$["RDPRF"]', 'STRING') AS `RDPRF`, 
 	 	try_variant_get(JSONFIELD, '$["MEGRU"]', 'STRING') AS `MEGRU`, 
 	 	try_variant_get(JSONFIELD, '$["VRKME_T"]', 'STRING') AS `VRKME_T`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_SDM_EV_KNMT') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING'),try_variant_get(JSONFIELD, '$["VTWEG"]', 'STRING'),try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),
	
	transform_data as (
	SELECT 
		`VKORG`, 
 	 	`VTWEG`, 
 	 	`KUNNR`, 
 	 	`MATNR`, 
 	 	`ERNAM`, 
 	 	`ERDAT`, 
 	 	`SORTL`, 
 	 	`KDMAT`, 
 	 	`POSTX`, 
 	 	`LPRIO`, 
 	 	`MINLF`, 
 	 	`MEINS`, 
 	 	`MEINS001`, 
 	 	`CHSPL`, 
 	 	`KZTLF`, 
 	 	`ANTLF`, 
 	 	`UNTTO`, 
 	 	`UEBTO`, 
 	 	`UEBTK`, 
 	 	`WERKS`, 
 	 	`RDPRF`, 
 	 	`MEGRU`, 
 	 	`VRKME_T`, 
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
		CAST(`VKORG` AS NVARCHAR) AS `VKORG`, 
 	 	CAST(`VTWEG` AS NVARCHAR) AS `VTWEG`, 
 	 	CAST(`KUNNR` AS NVARCHAR) AS `KUNNR`, 
 	 	CAST(`MATNR` AS NVARCHAR) AS `MATNR`, 
 	 	CAST(`ERNAM` AS NVARCHAR) AS `ERNAM`, 
 	 	CAST(`ERDAT` AS TIMESTAMP) AS `ERDAT`, 
 	 	CAST(`SORTL` AS NVARCHAR) AS `SORTL`, 
 	 	CAST(`KDMAT` AS NVARCHAR) AS `KDMAT`, 
 	 	CAST(`POSTX` AS NVARCHAR) AS `POSTX`, 
 	 	CAST(`LPRIO` AS VARCHAR) AS `LPRIO`, 
 	 	CAST(`MINLF` AS DOUBLE) AS `MINLF`, 
 	 	CAST(`MEINS` AS NVARCHAR) AS `MEINS`, 
 	 	CAST(`MEINS001` AS NVARCHAR) AS `MEINS001`, 
 	 	CAST(`CHSPL` AS NVARCHAR) AS `CHSPL`, 
 	 	CAST(`KZTLF` AS NVARCHAR) AS `KZTLF`, 
 	 	CAST(`ANTLF` AS DOUBLE) AS `ANTLF`, 
 	 	CAST(`UNTTO` AS DOUBLE) AS `UNTTO`, 
 	 	CAST(`UEBTO` AS DOUBLE) AS `UEBTO`, 
 	 	CAST(`UEBTK` AS NVARCHAR) AS `UEBTK`, 
 	 	CAST(`WERKS` AS NVARCHAR) AS `WERKS`, 
 	 	CAST(`RDPRF` AS NVARCHAR) AS `RDPRF`, 
 	 	CAST(`MEGRU` AS NVARCHAR) AS `MEGRU`, 
 	 	CAST(`VRKME_T` AS NVARCHAR) AS `VRKME_T`, 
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