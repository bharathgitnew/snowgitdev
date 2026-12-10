/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='SAP_US_SDT_EV_ZSDT0163_GMX',
    	  unique_key = ['VBELN',
    'POSNR'],
    	  transient=false,
    	  enabled=false
) }}

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING') AS `VBELN`,
 	 	try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING') AS `POSNR`,
 	 	try_variant_get(JSONFIELD, '$["ZRSCZ"]', 'STRING') AS `ZRSCZ`,
 	 	try_variant_get(JSONFIELD, '$["ZRFZZ"]', 'STRING') AS `ZRFZZ`,
 	 	try_variant_get(JSONFIELD, '$["ZRNZZ"]', 'STRING') AS `ZRNZZ`,
 	 	try_variant_get(JSONFIELD, '$["ZRANZ"]', 'STRING') AS `ZRANZ`,
 	 	try_variant_get(JSONFIELD, '$["ZRRNZ"]', 'STRING') AS `ZRRNZ`,
 	 	try_variant_get(JSONFIELD, '$["ZRRAN"]', 'STRING') AS `ZRRAN`,
 	 	try_variant_get(JSONFIELD, '$["ZMCNNM"]', 'STRING') AS `ZMCNNM`,
 	 	try_variant_get(JSONFIELD, '$["ZMCNNO"]', 'STRING') AS `ZMCNNO`,
 	 	try_variant_get(JSONFIELD, '$["ZDRZZ"]', 'STRING') AS `ZDRZZ`,
 	 	try_variant_get(JSONFIELD, '$["ZRSZZ"]', 'STRING') AS `ZRSZZ`,
 	 	try_variant_get(JSONFIELD, '$["ZRQSN"]', 'STRING') AS `ZRQSN`,
 	 	try_variant_get(JSONFIELD, '$["ZRPSN"]', 'STRING') AS `ZRPSN`,
 	 	try_variant_get(JSONFIELD, '$["ZZRMTZ"]', 'STRING') AS `ZZRMTZ`,
 	 	try_variant_get(JSONFIELD, '$["DEL_FLG"]', 'STRING') AS `DEL_FLG`,
 	 	try_variant_get(JSONFIELD, '$["C_DATE"]', 'STRING') AS `C_DATE`,
 	 	try_variant_get(JSONFIELD, '$["C_TIME"]', 'STRING') AS `C_TIME`,
 	 	try_variant_get(JSONFIELD, '$["C_USER"]', 'STRING') AS `C_USER`,
 	 	try_variant_get(JSONFIELD, '$["C_PGM"]', 'STRING') AS `C_PGM`,
 	 	try_variant_get(JSONFIELD, '$["U_DATE"]', 'STRING') AS `U_DATE`,
 	 	try_variant_get(JSONFIELD, '$["U_TIME"]', 'STRING') AS `U_TIME`,
 	 	try_variant_get(JSONFIELD, '$["U_USER"]', 'STRING') AS `U_USER`,
 	 	try_variant_get(JSONFIELD, '$["U_PGM"]', 'STRING') AS `U_PGM`,
 	 	try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING') AS `VKORG`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_US_SDT_EV_ZSDT0163_GMX') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING'),try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),

	transform_data as (
	SELECT
		`VBELN`,
 	 	`POSNR`,
 	 	`ZRSCZ`,
 	 	`ZRFZZ`,
 	 	`ZRNZZ`,
 	 	`ZRANZ`,
 	 	`ZRRNZ`,
 	 	`ZRRAN`,
 	 	`ZMCNNM`,
 	 	`ZMCNNO`,
 	 	`ZDRZZ`,
 	 	`ZRSZZ`,
 	 	`ZRQSN`,
 	 	`ZRPSN`,
 	 	`ZZRMTZ`,
 	 	`DEL_FLG`,
 	 	`C_DATE`,
 	 	`C_TIME`,
 	 	`C_USER`,
 	 	`C_PGM`,
 	 	`U_DATE`,
 	 	`U_TIME`,
 	 	`U_USER`,
 	 	`U_PGM`,
 	 	`VKORG`,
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
		CAST(`VBELN` AS NVARCHAR) AS `VBELN`,
 	 	CAST(`POSNR` AS VARCHAR) AS `POSNR`,
 	 	CAST(`ZRSCZ` AS NVARCHAR) AS `ZRSCZ`,
 	 	CAST(`ZRFZZ` AS NVARCHAR) AS `ZRFZZ`,
 	 	CAST(`ZRNZZ` AS NVARCHAR) AS `ZRNZZ`,
 	 	CAST(`ZRANZ` AS NVARCHAR) AS `ZRANZ`,
 	 	CAST(`ZRRNZ` AS NVARCHAR) AS `ZRRNZ`,
 	 	CAST(`ZRRAN` AS NVARCHAR) AS `ZRRAN`,
 	 	CAST(`ZMCNNM` AS NVARCHAR) AS `ZMCNNM`,
 	 	CAST(`ZMCNNO` AS NVARCHAR) AS `ZMCNNO`,
 	 	CAST(`ZDRZZ` AS NVARCHAR) AS `ZDRZZ`,
 	 	CAST(`ZRSZZ` AS NVARCHAR) AS `ZRSZZ`,
 	 	CAST(`ZRQSN` AS NVARCHAR) AS `ZRQSN`,
 	 	CAST(`ZRPSN` AS NVARCHAR) AS `ZRPSN`,
 	 	CAST(`ZZRMTZ` AS NVARCHAR) AS `ZZRMTZ`,
 	 	CAST(`DEL_FLG` AS NVARCHAR) AS `DEL_FLG`,
 	 	CAST(`C_DATE` AS TIMESTAMP) AS `C_DATE`,
 	 	CAST(`C_TIME` AS VARCHAR) AS `C_TIME`,
 	 	CAST(`C_USER` AS NVARCHAR) AS `C_USER`,
 	 	CAST(`C_PGM` AS NVARCHAR) AS `C_PGM`,
 	 	CAST(`U_DATE` AS TIMESTAMP) AS `U_DATE`,
 	 	CAST(`U_TIME` AS VARCHAR) AS `U_TIME`,
 	 	CAST(`U_USER` AS NVARCHAR) AS `U_USER`,
 	 	CAST(`U_PGM` AS NVARCHAR) AS `U_PGM`,
 	 	CAST(`VKORG` AS NVARCHAR) AS `VKORG`,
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