

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='insert_overwrite',
	  alias='SAP_SDT_EV_ZSDT0167_GMX',
	  transient=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["ZOZZZ"]', 'STRING') AS `ZOZZZ`,
 	 	try_variant_get(JSONFIELD, '$["ZDZZZ"]', 'STRING') AS `ZDZZZ`,
 	 	try_variant_get(JSONFIELD, '$["ZDIZZ"]', 'STRING') AS `ZDIZZ`,
 	 	try_variant_get(JSONFIELD, '$["ZSLZZ"]', 'STRING') AS `ZSLZZ`,
 	 	try_variant_get(JSONFIELD, '$["ZLST"]', 'STRING') AS `ZLST`,
 	 	try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS `MATNR`,
 	 	try_variant_get(JSONFIELD, '$["ZRQZZ"]', 'STRING') AS `ZRQZZ`,
 	 	try_variant_get(JSONFIELD, '$["ZIEME"]', 'STRING') AS `ZIEME`,
 	 	try_variant_get(JSONFIELD, '$["ZBUZZ"]', 'STRING') AS `ZBUZZ`,
 	 	try_variant_get(JSONFIELD, '$["ZGDOLS"]', 'STRING') AS `ZGDOLS`,
 	 	try_variant_get(JSONFIELD, '$["ZTOEZ"]', 'STRING') AS `ZTOEZ`,
 	 	try_variant_get(JSONFIELD, '$["ZCCIIM"]', 'STRING') AS `ZCCIIM`,
 	 	try_variant_get(JSONFIELD, '$["ZSCWN"]', 'STRING') AS `ZSCWN`,
 	 	try_variant_get(JSONFIELD, '$["DEL_FLG"]', 'STRING') AS `DEL_FLG`,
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
	from {{ source('SAPH','SAP_SDT_EV_ZSDT0167_GMX') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["ZOZZZ"]', 'STRING'),try_variant_get(JSONFIELD, '$["ZDZZZ"]', 'STRING'),try_variant_get(JSONFIELD, '$["ZDIZZ"]', 'STRING'),try_variant_get(JSONFIELD, '$["ZSLZZ"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`ZOZZZ`,
 	 	`ZDZZZ`,
 	 	LPAD(`ZDIZZ`,6,'0') AS `ZDIZZ`,
 	 	LPAD(`ZSLZZ`,4,'0') AS `ZSLZZ`,
 	 	COALESCE(`ZLST`,'') AS `ZLST`,
 	 	`MATNR`,
 	 	`ZRQZZ`,
 	 	`ZIEME`,
 	 	`ZBUZZ`,
 	 	`ZGDOLS`,
 	 	`ZTOEZ`,
 	 	`ZCCIIM`,
 	 	`ZSCWN`,
		Case when `DEL_FLG`='X' then 'true' else 'false' end as `DEL_FLG`,
 	 	`C_DATE`,
 	 	`C_TIME`,
 	 	`C_USER`,
 	 	`C_PGM`,
 	 	`U_DATE`,
 	 	`U_TIME`,
 	 	`U_USER`,
		coalesce(`U_PGM`,'', 0) as `U_PGM`,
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
		CAST(`ZOZZZ` AS NVARCHAR) AS `ZOZZZ`,
 	 	CAST(`ZDZZZ` AS NVARCHAR) AS `ZDZZZ`,
 	 	CAST(`ZDIZZ` AS VARCHAR) AS `ZDIZZ`,
 	 	CAST(`ZSLZZ` AS VARCHAR) AS `ZSLZZ`,
 	 	CAST(`ZLST` AS NVARCHAR) AS `ZLST`,
 	 	CAST(`MATNR` AS NVARCHAR) AS `MATNR`,
 	 	CAST(`ZRQZZ` AS DOUBLE) AS `ZRQZZ`,
 	 	CAST(`ZIEME` AS NVARCHAR) AS `ZIEME`,
 	 	CAST(`ZBUZZ` AS NVARCHAR) AS `ZBUZZ`,
 	 	CAST(`ZGDOLS` AS TIMESTAMP) AS `ZGDOLS`,
 	 	CAST(`ZTOEZ` AS VARCHAR) AS `ZTOEZ`,
 	 	CAST(`ZCCIIM` AS NVARCHAR) AS `ZCCIIM`,
 	 	CAST(`ZSCWN` AS NVARCHAR) AS `ZSCWN`,
 	 	CAST(`DEL_FLG` AS NVARCHAR) AS `DEL_FLG`,
 	 	CAST(`C_DATE` AS TIMESTAMP) AS `C_DATE`,
 	 	CAST(`C_TIME` AS VARCHAR) AS `C_TIME`,
 	 	CAST(`C_USER` AS NVARCHAR) AS `C_USER`,
 	 	CAST(`C_PGM` AS NVARCHAR) AS `C_PGM`,
 	 	CAST(`U_DATE` AS TIMESTAMP) AS `U_DATE`,
 	 	CAST(`U_TIME` AS VARCHAR) AS `U_TIME`,
 	 	CAST(`U_USER` AS NVARCHAR) AS `U_USER`,
 	 	CAST(`U_PGM` AS NVARCHAR) AS `U_PGM`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS NVARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

