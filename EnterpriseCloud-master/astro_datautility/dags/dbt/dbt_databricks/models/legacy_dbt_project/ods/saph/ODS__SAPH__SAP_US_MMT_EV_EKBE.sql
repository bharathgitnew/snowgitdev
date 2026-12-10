

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='merge',
	  alias='SAP_US_MMT_EV_EKBE',
	  unique_key = ['EBELN','EBELP','ZEKKN','VGABE','GJAHR','BELNR','BUZEI'],
	  transient=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["EBELN"]', 'STRING') AS `EBELN`,
 	 	try_variant_get(JSONFIELD, '$["EBELP"]', 'STRING') AS `EBELP`,
 	 	try_variant_get(JSONFIELD, '$["ZEKKN"]', 'STRING') AS `ZEKKN`,
 	 	try_variant_get(JSONFIELD, '$["VGABE"]', 'STRING') AS `VGABE`,
 	 	try_variant_get(JSONFIELD, '$["GJAHR"]', 'STRING') AS `GJAHR`,
 	 	try_variant_get(JSONFIELD, '$["BELNR"]', 'STRING') AS `BELNR`,
 	 	try_variant_get(JSONFIELD, '$["BUZEI"]', 'STRING') AS `BUZEI`,
 	 	try_variant_get(JSONFIELD, '$["BEWTP"]', 'STRING') AS `BEWTP`,
 	 	try_variant_get(JSONFIELD, '$["BWART"]', 'STRING') AS `BWART`,
 	 	try_variant_get(JSONFIELD, '$["BUDAT"]', 'STRING') AS `BUDAT`,
 	 	try_variant_get(JSONFIELD, '$["SHKZG"]', 'STRING') AS `SHKZG`,
 	 	try_variant_get(JSONFIELD, '$["ZEIND"]', 'STRING') AS `ZEIND`,
 	 	try_variant_get(JSONFIELD, '$["MENGE"]', 'STRING') AS `MENGE`,
 	 	try_variant_get(JSONFIELD, '$["MEINS"]', 'STRING') AS `MEINS`,
 	 	try_variant_get(JSONFIELD, '$["DMBTR"]', 'STRING') AS `DMBTR`,
 	 	try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS `WAERS`,
 	 	try_variant_get(JSONFIELD, '$["WRBTR"]', 'STRING') AS `WRBTR`,
 	 	try_variant_get(JSONFIELD, '$["WAERS001"]', 'STRING') AS `WAERS001`,
 	 	try_variant_get(JSONFIELD, '$["WAERS002"]', 'STRING') AS `WAERS002`,
 	 	try_variant_get(JSONFIELD, '$["ZMENG"]', 'STRING') AS `ZMENG`,
 	 	try_variant_get(JSONFIELD, '$["MEINS001"]', 'STRING') AS `MEINS001`,
 	 	try_variant_get(JSONFIELD, '$["ZMEIN"]', 'STRING') AS `ZMEIN`,
 	 	try_variant_get(JSONFIELD, '$["ZNEWR"]', 'STRING') AS `ZNEWR`,
 	 	try_variant_get(JSONFIELD, '$["WAERS003"]', 'STRING') AS `WAERS003`,
 	 	try_variant_get(JSONFIELD, '$["WAERS004"]', 'STRING') AS `WAERS004`,
 	 	try_variant_get(JSONFIELD, '$["ZWAER"]', 'STRING') AS `ZWAER`,
 	 	try_variant_get(JSONFIELD, '$["MEINS002"]', 'STRING') AS `MEINS002`,
 	 	try_variant_get(JSONFIELD, '$["SRVPOS"]', 'STRING') AS `SRVPOS`,
 	 	try_variant_get(JSONFIELD, '$["LFPOS"]', 'STRING') AS `LFPOS`,
 	 	try_variant_get(JSONFIELD, '$["LFBNR"]', 'STRING') AS `LFBNR`,
 	 	try_variant_get(JSONFIELD, '$["BPWES"]', 'STRING') AS `BPWES`,
 	 	try_variant_get(JSONFIELD, '$["BPRME"]', 'STRING') AS `BPRME`,
 	 	try_variant_get(JSONFIELD, '$["WESBS"]', 'STRING') AS `WESBS`,
 	 	try_variant_get(JSONFIELD, '$["MEINS003"]', 'STRING') AS `MEINS003`,
 	 	try_variant_get(JSONFIELD, '$["XBLNR"]', 'STRING') AS `XBLNR`,
 	 	try_variant_get(JSONFIELD, '$["LSMNG"]', 'STRING') AS `LSMNG`,
 	 	try_variant_get(JSONFIELD, '$["LSMEH"]', 'STRING') AS `LSMEH`,
 	 	try_variant_get(JSONFIELD, '$["LSMEH001"]', 'STRING') AS `LSMEH001`,
 	 	try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS `ERNAM`,
 	 	try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`,
 	 	try_variant_get(JSONFIELD, '$["BPMNG"]', 'STRING') AS `BPMNG`,
 	 	try_variant_get(JSONFIELD, '$["BPRME001"]', 'STRING') AS `BPRME001`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_US_MMT_EV_EKBE') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["EBELN"]', 'STRING'),try_variant_get(JSONFIELD, '$["EBELP"]', 'STRING'),try_variant_get(JSONFIELD, '$["ZEKKN"]', 'STRING'),try_variant_get(JSONFIELD, '$["VGABE"]', 'STRING'),try_variant_get(JSONFIELD, '$["GJAHR"]', 'STRING'),try_variant_get(JSONFIELD, '$["BELNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["BUZEI"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`EBELN`,
		LPAD(coalesce(`EBELP`,'', 0),5,'0') as `EBELP`,
 	 	`ZEKKN`,
 	 	`VGABE`,
 	 	COALESCE(`GJAHR`,'') AS `GJAHR`,--Changes as a part of GMX migration
 	 	`BELNR`,
		LPAD(coalesce(`BUZEI`,'', 0),4,'0') as `BUZEI`,
 	 	`BEWTP`,
 	 	COALESCE(`BWART`,'') AS `BWART`,--Changes as a part of GMX migration
 	 	REGEXP_REPLACE(try_to_date(`BUDAT`),'-','') AS `BUDAT`,--Changes as a part of GMX migration
 	 	COALESCE(`SHKZG`,'') AS `SHKZG`,--Changes as a part of GMX migration
 	 	`ZEIND`,
 	 	`MENGE`,
 	 	`MEINS`,
 	 	`DMBTR`,
 	 	`WAERS`,
 	 	`WRBTR`,
 	 	`WAERS001`,
 	 	`WAERS002`,
 	 	`ZMENG`,
 	 	`MEINS001`,
 	 	`ZMEIN`,
 	 	`ZNEWR`,
 	 	`WAERS003`,
 	 	`WAERS004`,
 	 	`ZWAER`,
 	 	`MEINS002`,
 	 	COALESCE(`SRVPOS`,'') AS `SRVPOS`,--Changes as a part of GMX migration
 	 	`LFPOS`,
 	 	COALESCE(`LFBNR`,'') AS `LFBNR`,--Changes as a part of GMX migration
 	 	`BPWES`,
 	 	`BPRME`,
 	 	`WESBS`,
 	 	`MEINS003`,
 	 	COALESCE(`XBLNR`,'') AS `XBLNR`,--Changes as a part of GMX migration
 	 	`LSMNG`,
 	 	COALESCE(`LSMEH`,'') AS `LSMEH`,--Changes as a part of GMX migration
 	 	`LSMEH001`,
 	 	COALESCE(`ERNAM`,'') AS `ERNAM`,--Changes as a part of GMX migration
 	 	`BUKRS`,
 	 	`BPMNG`,
 	 	`BPRME001`,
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
		CAST(`EBELN` AS NVARCHAR) AS `EBELN`,
 	 	CAST(`EBELP` AS VARCHAR) AS `EBELP`,
 	 	CAST(`ZEKKN` AS VARCHAR) AS `ZEKKN`,
 	 	CAST(`VGABE` AS NVARCHAR) AS `VGABE`,
 	 	CAST(`GJAHR` AS VARCHAR) AS `GJAHR`,
 	 	CAST(`BELNR` AS NVARCHAR) AS `BELNR`,
 	 	CAST(`BUZEI` AS VARCHAR) AS `BUZEI`,
 	 	CAST(`BEWTP` AS NVARCHAR) AS `BEWTP`,
 	 	CAST(`BWART` AS NVARCHAR) AS `BWART`,
 	 	CAST(`BUDAT` AS NVARCHAR) AS `BUDAT`,
 	 	CAST(`SHKZG` AS NVARCHAR) AS `SHKZG`,
 	 	CAST(`ZEIND` AS TIMESTAMP) AS `ZEIND`,
 	 	CAST(`MENGE` AS DOUBLE) AS `MENGE`,
 	 	CAST(`MEINS` AS NVARCHAR) AS `MEINS`,
 	 	CAST(`DMBTR` AS DOUBLE) AS `DMBTR`,
 	 	CAST(`WAERS` AS NVARCHAR) AS `WAERS`,
 	 	CAST(`WRBTR` AS DOUBLE) AS `WRBTR`,
 	 	CAST(`WAERS001` AS NVARCHAR) AS `WAERS001`,
 	 	CAST(`WAERS002` AS NVARCHAR) AS `WAERS002`,
 	 	CAST(`ZMENG` AS DOUBLE) AS `ZMENG`,
 	 	CAST(`MEINS001` AS NVARCHAR) AS `MEINS001`,
 	 	CAST(`ZMEIN` AS NVARCHAR) AS `ZMEIN`,
 	 	CAST(`ZNEWR` AS DOUBLE) AS `ZNEWR`,
 	 	CAST(`WAERS003` AS NVARCHAR) AS `WAERS003`,
 	 	CAST(`WAERS004` AS NVARCHAR) AS `WAERS004`,
 	 	CAST(`ZWAER` AS NVARCHAR) AS `ZWAER`,
 	 	CAST(`MEINS002` AS NVARCHAR) AS `MEINS002`,
 	 	CAST(`SRVPOS` AS NVARCHAR) AS `SRVPOS`,
 	 	CAST(`LFPOS` AS VARCHAR) AS `LFPOS`,
 	 	CAST(`LFBNR` AS NVARCHAR) AS `LFBNR`,
 	 	CAST(`BPWES` AS DOUBLE) AS `BPWES`,
 	 	CAST(`BPRME` AS NVARCHAR) AS `BPRME`,
 	 	CAST(`WESBS` AS DOUBLE) AS `WESBS`,
 	 	CAST(`MEINS003` AS NVARCHAR) AS `MEINS003`,
 	 	CAST(`XBLNR` AS NVARCHAR) AS `XBLNR`,
 	 	CAST(`LSMNG` AS DOUBLE) AS `LSMNG`,
 	 	CAST(`LSMEH` AS NVARCHAR) AS `LSMEH`,
 	 	CAST(`LSMEH001` AS NVARCHAR) AS `LSMEH001`,
 	 	CAST(`ERNAM` AS NVARCHAR) AS `ERNAM`,
 	 	CAST(`BUKRS` AS NVARCHAR) AS `BUKRS`,
 	 	CAST(`BPMNG` AS DOUBLE) AS `BPMNG`,
 	 	CAST(`BPRME001` AS NVARCHAR) AS `BPRME001`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS NVARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

