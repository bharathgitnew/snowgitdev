

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='merge',
	  alias='SAP_SDT_EV_ZSDT2004_GMX',
	  unique_key = ['SEQNO'],
	  transient=false,
	  enabled=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["SEQNO"]', 'STRING') AS `SEQNO`,
 	 	try_variant_get(JSONFIELD, '$["PRC_STS"]', 'STRING') AS `PRC_STS`,
 	 	try_variant_get(JSONFIELD, '$["AUFNR"]', 'STRING') AS `AUFNR`,
 	 	try_variant_get(JSONFIELD, '$["VORNR"]', 'STRING') AS `VORNR`,
 	 	try_variant_get(JSONFIELD, '$["BUDAT"]', 'STRING') AS `BUDAT`,
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`,
 	 	try_variant_get(JSONFIELD, '$["ZSEQUE"]', 'STRING') AS `ZSEQUE`,
 	 	try_variant_get(JSONFIELD, '$["ARBPL"]', 'STRING') AS `ARBPL`,
 	 	try_variant_get(JSONFIELD, '$["ZKUNNR"]', 'STRING') AS `ZKUNNR`,
 	 	try_variant_get(JSONFIELD, '$["ZACTBC"]', 'STRING') AS `ZACTBC`,
 	 	try_variant_get(JSONFIELD, '$["ZACTWH"]', 'STRING') AS `ZACTWH`,
 	 	try_variant_get(JSONFIELD, '$["C_DATE"]', 'STRING') AS `C_DATE`,
 	 	try_variant_get(JSONFIELD, '$["C_TIME"]', 'STRING') AS `C_TIME`,
 	 	try_variant_get(JSONFIELD, '$["C_USER"]', 'STRING') AS `C_USER`,
 	 	try_variant_get(JSONFIELD, '$["C_PGM"]', 'STRING') AS `C_PGM`,
 	 	try_variant_get(JSONFIELD, '$["U_DATE"]', 'STRING') AS `U_DATE`,
 	 	try_variant_get(JSONFIELD, '$["U_TIME"]', 'STRING') AS `U_TIME`,
 	 	try_variant_get(JSONFIELD, '$["U_USER"]', 'STRING') AS `U_USER`,
 	 	try_variant_get(JSONFIELD, '$["U_PGM"]', 'STRING') AS `U_PGM`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_SDT_EV_ZSDT2004_GMX') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["SEQNO"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		LPAD(coalesce(`SEQNO`,'', 0),10,'0') as `SEQNO`,
 	 	`PRC_STS`,
		coalesce(`AUFNR`,'', 0) as `AUFNR`,
		LPAD(coalesce(`VORNR`,'', 0),4,'0') as `VORNR`,
		COALESCE(REGEXP_REPLACE(try_to_date(`BUDAT`),'-',''),'') as `BUDAT`,
 	 	`WERKS`,
		coalesce(`ZSEQUE`,'', 0) as `ZSEQUE`,
		coalesce(`ARBPL`,'', 0) as `ARBPL`,
		LPAD(coalesce(`ZKUNNR`,'', 0),6,'0') as `ZKUNNR`,
		coalesce(`ZACTBC`,'', 0) as `ZACTBC`,
		coalesce(`ZACTWH`,'', 0) as `ZACTWH`,
		COALESCE(REGEXP_REPLACE(try_to_date(`C_DATE`),'-',''),'') as `C_DATE`,
		REGEXP_REPLACE(`C_TIME`,':') as `C_TIME`,
 	 	`C_USER`,
 	 	`C_PGM`,
		COALESCE(REGEXP_REPLACE(try_to_date(`U_DATE`),'-',''),'') as `U_DATE`,
		REGEXP_REPLACE(`U_TIME`,':') as `U_TIME`,
		coalesce(`U_USER`,'', 0) as `U_USER`,
 	 	`U_PGM`,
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
		CAST(`SEQNO` AS VARCHAR) AS `SEQNO`,
 	 	CAST(`PRC_STS` AS VARCHAR) AS `PRC_STS`,
 	 	CAST(`AUFNR` AS VARCHAR) AS `AUFNR`,
 	 	CAST(`VORNR` AS VARCHAR) AS `VORNR`,
 	 	CAST(`BUDAT` AS VARCHAR) AS `BUDAT`,
 	 	CAST(`WERKS` AS VARCHAR) AS `WERKS`,
 	 	CAST(`ZSEQUE` AS VARCHAR) AS `ZSEQUE`,
 	 	CAST(`ARBPL` AS VARCHAR) AS `ARBPL`,
 	 	CAST(`ZKUNNR` AS VARCHAR) AS `ZKUNNR`,
 	 	CAST(`ZACTBC` AS VARCHAR) AS `ZACTBC`,
 	 	CAST(`ZACTWH` AS VARCHAR) AS `ZACTWH`,
 	 	CAST(`C_DATE` AS VARCHAR) AS `C_DATE`,
 	 	CAST(`C_TIME` AS VARCHAR) AS `C_TIME`,
 	 	CAST(`C_USER` AS VARCHAR) AS `C_USER`,
 	 	CAST(`C_PGM` AS VARCHAR) AS `C_PGM`,
 	 	CAST(`U_DATE` AS VARCHAR) AS `U_DATE`,
 	 	CAST(`U_TIME` AS VARCHAR) AS `U_TIME`,
 	 	CAST(`U_USER` AS VARCHAR) AS `U_USER`,
 	 	CAST(`U_PGM` AS VARCHAR) AS `U_PGM`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS VARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

