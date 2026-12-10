

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='insert_overwrite',
	  alias='SAP_SDT_EV_FPLT_GMX',
	  enabled=false,
	  transient=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["FPLNR"]', 'STRING') AS `FPLNR`,
 	 	try_variant_get(JSONFIELD, '$["FPLTR"]', 'STRING') AS `FPLTR`,
 	 	try_variant_get(JSONFIELD, '$["FPTTP"]', 'STRING') AS `FPTTP`,
 	 	try_variant_get(JSONFIELD, '$["TETXT"]', 'STRING') AS `TETXT`,
 	 	try_variant_get(JSONFIELD, '$["FKDAT"]', 'STRING') AS `FKDAT`,
 	 	try_variant_get(JSONFIELD, '$["FAREG"]', 'STRING') AS `FAREG`,
 	 	try_variant_get(JSONFIELD, '$["FPROZ"]', 'STRING') AS `FPROZ`,
 	 	try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS `WAERS`,
 	 	try_variant_get(JSONFIELD, '$["FAKWR"]', 'STRING') AS `FAKWR`,
 	 	try_variant_get(JSONFIELD, '$["FAKSP"]', 'STRING') AS `FAKSP`,
 	 	try_variant_get(JSONFIELD, '$["FKARV"]', 'STRING') AS `FKARV`,
 	 	try_variant_get(JSONFIELD, '$["FKSAF"]', 'STRING') AS `FKSAF`,
 	 	try_variant_get(JSONFIELD, '$["PERIO"]', 'STRING') AS `PERIO`,
 	 	try_variant_get(JSONFIELD, '$["ZTERM"]', 'STRING') AS `ZTERM`,
 	 	try_variant_get(JSONFIELD, '$["NFDAT"]', 'STRING') AS `NFDAT`,
 	 	try_variant_get(JSONFIELD, '$["TEMAN"]', 'STRING') AS `TEMAN`,
 	 	try_variant_get(JSONFIELD, '$["AFDAT"]', 'STRING') AS `AFDAT`,
 	 	try_variant_get(JSONFIELD, '$["NETWR"]', 'STRING') AS `NETWR`,
 	 	try_variant_get(JSONFIELD, '$["NETPR"]', 'STRING') AS `NETPR`,
 	 	try_variant_get(JSONFIELD, '$["KZWI1"]', 'STRING') AS `KZWI1`,
 	 	try_variant_get(JSONFIELD, '$["CMPRE"]', 'STRING') AS `CMPRE`,
 	 	try_variant_get(JSONFIELD, '$["PRSOK"]', 'STRING') AS `PRSOK`,
 	 	try_variant_get(JSONFIELD, '$["CMPRE_FLT"]', 'STRING') AS `CMPRE_FLT`,
 	 	try_variant_get(JSONFIELD, '$["OFKDAT"]', 'STRING') AS `OFKDAT`,
 	 	try_variant_get(JSONFIELD, '$["SET_BY_FINAL"]', 'STRING') AS `SET_BY_FINAL`,
 	 	try_variant_get(JSONFIELD, '$["DB_KEY"]', 'STRING') AS `DB_KEY`,
 	 	try_variant_get(JSONFIELD, '$["PARENT_KEY"]', 'STRING') AS `PARENT_KEY`,
 	 	try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING') AS `VKORG`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_SDT_EV_FPLT_GMX') }}
	    WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_SDT_EV_FPLT_GMX') }})
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		LPAD(coalesce(`FPLNR`,'', 0),10,'0') as `FPLNR`,
		LPAD(coalesce(`FPLTR`,'', 0),6,'0') as `FPLTR`,
		coalesce(`FPTTP`,'', 0) as `FPTTP`,
		coalesce(`TETXT`,'', 0) as `TETXT`,
		COALESCE(REGEXP_REPLACE(try_to_date(`FKDAT`),'-',''),'') as `FKDAT`,
		coalesce(`FAREG`,'', 0) as `FAREG`,
		coalesce(`FPROZ`,'', 0) as `FPROZ`,
		coalesce(`WAERS`,'', 0) as `WAERS`,
		coalesce(`FAKWR`,'', 0) as `FAKWR`,
		coalesce(`FAKSP`,'', 0) as `FAKSP`,
		coalesce(`FKARV`,'', 0) as `FKARV`,
 	 	coalesce(`FKSAF`,'', 0) as `FKSAF`,
		coalesce(`PERIO`,'', 0) as `PERIO`,
 	 	coalesce(`ZTERM`,'', 0) as `ZTERM`,
		COALESCE(REGEXP_REPLACE(try_to_date(`NFDAT`),'-',''),'') as `NFDAT`,
 	 	coalesce(`TEMAN`,'', 0) as `TEMAN`,
		COALESCE(REGEXP_REPLACE(try_to_date(`AFDAT`),'-',''),'') as `AFDAT`,
		coalesce(`NETWR`,'', 0) as `NETWR`,
		coalesce(`NETPR`,'', 0) as `NETPR`,
		coalesce(`KZWI1`,'', 0) as `KZWI1`,
		coalesce(`CMPRE`,'', 0) as `CMPRE`,
		Case when `PRSOK`='X' then 'true' else 'false' end as `PRSOK`,
		coalesce(`CMPRE_FLT`,'', 0) as `CMPRE_FLT`,
		COALESCE(REGEXP_REPLACE(try_to_date(`OFKDAT`),'-',''),'') as `OFKDAT`,
		Case when `SET_BY_FINAL`='X' then 'true' else 'false' end as `SET_BY_FINAL`,
 	 	`DB_KEY`,
 	 	`PARENT_KEY`,
 	 	`VKORG`,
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
		CAST(`FPLNR` AS VARCHAR) AS `FPLNR`,
 	 	CAST(`FPLTR` AS VARCHAR) AS `FPLTR`,
 	 	CAST(`FPTTP` AS VARCHAR) AS `FPTTP`,
 	 	CAST(`TETXT` AS VARCHAR) AS `TETXT`,
 	 	CAST(`FKDAT` AS VARCHAR) AS `FKDAT`,
 	 	CAST(`FAREG` AS VARCHAR) AS `FAREG`,
 	 	CAST(`FPROZ` AS VARCHAR) AS `FPROZ`,
 	 	CAST(`WAERS` AS VARCHAR) AS `WAERS`,
 	 	CAST(`FAKWR` AS VARCHAR) AS `FAKWR`,
 	 	CAST(`FAKSP` AS VARCHAR) AS `FAKSP`,
 	 	CAST(`FKARV` AS VARCHAR) AS `FKARV`,
 	 	CAST(`FKSAF` AS VARCHAR) AS `FKSAF`,
 	 	CAST(`PERIO` AS VARCHAR) AS `PERIO`,
 	 	CAST(`ZTERM` AS VARCHAR) AS `ZTERM`,
 	 	CAST(`NFDAT` AS VARCHAR) AS `NFDAT`,
 	 	CAST(`TEMAN` AS VARCHAR) AS `TEMAN`,
 	 	CAST(`AFDAT` AS VARCHAR) AS `AFDAT`,
 	 	CAST(`NETWR` AS VARCHAR) AS `NETWR`,
 	 	CAST(`NETPR` AS VARCHAR) AS `NETPR`,
 	 	CAST(`KZWI1` AS VARCHAR) AS `KZWI1`,
 	 	CAST(`CMPRE` AS VARCHAR) AS `CMPRE`,
 	 	CAST(`PRSOK` AS VARCHAR) AS `PRSOK`,
 	 	CAST(`CMPRE_FLT` AS VARCHAR) AS `CMPRE_FLT`,
 	 	CAST(`OFKDAT` AS VARCHAR) AS `OFKDAT`,
 	 	CAST(`SET_BY_FINAL` AS VARCHAR) AS `SET_BY_FINAL`,
 	 	CAST(`DB_KEY` AS VARCHAR) AS `DB_KEY`,
 	 	CAST(`PARENT_KEY` AS VARCHAR) AS `PARENT_KEY`,
 	 	CAST(`VKORG` AS VARCHAR) AS `VKORG`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS VARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

