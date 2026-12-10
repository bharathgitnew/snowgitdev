

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='merge',
	  alias='SAP_MMM_EV_EORD',
	  unique_key = ['MATNR','WERKS','ZEORD'],
	  transient=false,
	  enabled=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS `MATNR`,
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`,
 	 	try_variant_get(JSONFIELD, '$["ZEORD"]', 'STRING') AS `ZEORD`,
 	 	try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS `ERDAT`,
 	 	try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS `ERNAM`,
 	 	try_variant_get(JSONFIELD, '$["VDATU"]', 'STRING') AS `VDATU`,
 	 	try_variant_get(JSONFIELD, '$["BDATU"]', 'STRING') AS `BDATU`,
 	 	try_variant_get(JSONFIELD, '$["LIFNR"]', 'STRING') AS `LIFNR`,
 	 	try_variant_get(JSONFIELD, '$["FLIFN"]', 'STRING') AS `FLIFN`,
 	 	try_variant_get(JSONFIELD, '$["EBELN"]', 'STRING') AS `EBELN`,
 	 	try_variant_get(JSONFIELD, '$["EBELP"]', 'STRING') AS `EBELP`,
 	 	try_variant_get(JSONFIELD, '$["FEBEL"]', 'STRING') AS `FEBEL`,
 	 	try_variant_get(JSONFIELD, '$["RESWK"]', 'STRING') AS `RESWK`,
 	 	try_variant_get(JSONFIELD, '$["FRESW"]', 'STRING') AS `FRESW`,
 	 	try_variant_get(JSONFIELD, '$["EMATN"]', 'STRING') AS `EMATN`,
 	 	try_variant_get(JSONFIELD, '$["NOTKZ"]', 'STRING') AS `NOTKZ`,
 	 	try_variant_get(JSONFIELD, '$["EKORG"]', 'STRING') AS `EKORG`,
 	 	try_variant_get(JSONFIELD, '$["VRTYP"]', 'STRING') AS `VRTYP`,
 	 	try_variant_get(JSONFIELD, '$["EORTP"]', 'STRING') AS `EORTP`,
 	 	try_variant_get(JSONFIELD, '$["AUTET"]', 'STRING') AS `AUTET`,
 	 	try_variant_get(JSONFIELD, '$["MEINS"]', 'STRING') AS `MEINS`,
 	 	try_variant_get(JSONFIELD, '$["LOGSY"]', 'STRING') AS `LOGSY`,
 	 	try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING') AS `SOBKZ`,
 	 	try_variant_get(JSONFIELD, '$["LASTCHANGEDATETIME"]', 'STRING') AS `LASTCHANGEDATETIME`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_MMM_EV_EORD') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING'),try_variant_get(JSONFIELD, '$["ZEORD"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`MATNR`,
 	 	`WERKS`,
 	 	LPAD(`ZEORD`,5,'0') AS `ZEORD`,
		COALESCE(REGEXP_REPLACE(try_to_date(`ERDAT`),'-',''),'') as `ERDAT`,
 	 	`ERNAM`,
		COALESCE(REGEXP_REPLACE(TO_DATE(`VDATU`),'-',''),'') as `VDATU`,
 	 	REGEXP_REPLACE(try_to_date(`BDATU`),'-','') AS `BDATU`,
 	 	`LIFNR`,
 	 	CASE WHEN `FLIFN`='X' THEN 'true' ELSE 'false' END AS `FLIFN`,
 	 	COALESCE(`EBELN`,'') AS `EBELN`,
 	 	LPAD(`EBELP`,5,'0') AS `EBELP`,
 	 	CASE WHEN `FEBEL`='X' THEN 'true' ELSE 'false' END AS `FEBEL`,
 	 	COALESCE(`RESWK`,'') AS `RESWK`,
 	 	CASE WHEN `FRESW`='X' THEN 'true' ELSE 'false' END AS `FRESW`,
 	 	COALESCE(`EMATN`,'') AS `EMATN`,
 	 	CASE WHEN `NOTKZ`='X' THEN 'true' ELSE 'false' END AS `NOTKZ`,
 	 	`EKORG`,
 	 	COALESCE(`VRTYP`,'') AS `VRTYP`,
 	 	`EORTP`,
 	 	COALESCE(`AUTET`,'') AS `AUTET`,
 	 	COALESCE(`MEINS`,'') AS `MEINS`,
 	 	COALESCE(`LOGSY`,'') AS `LOGSY`,
 	 	COALESCE(`SOBKZ`,'') AS `SOBKZ`,
 	 	`LASTCHANGEDATETIME`,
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
		CAST(`MATNR` AS NVARCHAR) AS `MATNR`,
 	 	CAST(`WERKS` AS NVARCHAR) AS `WERKS`,
 	 	CAST(`ZEORD` AS VARCHAR) AS `ZEORD`,
 	 	CAST(`ERDAT` AS TIMESTAMP) AS `ERDAT`,
 	 	CAST(`ERNAM` AS NVARCHAR) AS `ERNAM`,
 	 	CAST(`VDATU` AS TIMESTAMP) AS `VDATU`,
 	 	CAST(`BDATU` AS VARCHAR) AS `BDATU`,
 	 	CAST(`LIFNR` AS NVARCHAR) AS `LIFNR`,
 	 	CAST(`FLIFN` AS NVARCHAR) AS `FLIFN`,
 	 	CAST(`EBELN` AS NVARCHAR) AS `EBELN`,
 	 	CAST(`EBELP` AS VARCHAR) AS `EBELP`,
 	 	CAST(`FEBEL` AS NVARCHAR) AS `FEBEL`,
 	 	CAST(`RESWK` AS NVARCHAR) AS `RESWK`,
 	 	CAST(`FRESW` AS NVARCHAR) AS `FRESW`,
 	 	CAST(`EMATN` AS NVARCHAR) AS `EMATN`,
 	 	CAST(`NOTKZ` AS NVARCHAR) AS `NOTKZ`,
 	 	CAST(`EKORG` AS NVARCHAR) AS `EKORG`,
 	 	CAST(`VRTYP` AS NVARCHAR) AS `VRTYP`,
 	 	CAST(`EORTP` AS NVARCHAR) AS `EORTP`,
 	 	CAST(`AUTET` AS NVARCHAR) AS `AUTET`,
 	 	CAST(`MEINS` AS NVARCHAR) AS `MEINS`,
 	 	CAST(`LOGSY` AS NVARCHAR) AS `LOGSY`,
 	 	CAST(`SOBKZ` AS NVARCHAR) AS `SOBKZ`,
 	 	CAST(`LASTCHANGEDATETIME` AS DOUBLE) AS `LASTCHANGEDATETIME`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS NVARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

