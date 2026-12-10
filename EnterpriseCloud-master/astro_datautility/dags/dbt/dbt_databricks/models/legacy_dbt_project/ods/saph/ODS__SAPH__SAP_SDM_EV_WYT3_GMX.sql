

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='insert_overwrite',
	  alias='SAP_SDM_EV_WYT3_GMX',
	  transient=false,
	  enabled=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["LIFNR"]', 'STRING') AS `LIFNR`,
 	 	try_variant_get(JSONFIELD, '$["EKORG"]', 'STRING') AS `EKORG`,
 	 	try_variant_get(JSONFIELD, '$["LTSNR"]', 'STRING') AS `LTSNR`,
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`,
 	 	try_variant_get(JSONFIELD, '$["PARVW"]', 'STRING') AS `PARVW`,
 	 	try_variant_get(JSONFIELD, '$["PARZA"]', 'STRING') AS `PARZA`,
 	 	try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS `ERNAM`,
 	 	try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS `ERDAT`,
 	 	try_variant_get(JSONFIELD, '$["LIFN2"]', 'STRING') AS `LIFN2`,
 	 	try_variant_get(JSONFIELD, '$["DEFPA"]', 'STRING') AS `DEFPA`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_SDM_EV_WYT3_GMX') }}
	    WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_SDM_EV_WYT3_GMX') }})
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`LIFNR`,
 	 	`EKORG`,
 	 	COALESCE(`LTSNR`,'') AS `LTSNR`,--Changes as a part of GMX migration
 	 	COALESCE(`WERKS`,'') AS `WERKS`,--Changes as a part of GMX migration
 	 	`PARVW`,
 	 	LPAD(`PARZA`,3,'0') AS `PARZA`,
 	 	COALESCE(`ERNAM`,'') AS `ERNAM`,--Changes as a part of GMX migration
 	 	COALESCE(REGEXP_REPLACE(try_to_date(`ERDAT`),'-',''),'') AS `ERDAT`,--Changes as a part of GMX migration
 	 	`LIFN2`,
		Case when `DEFPA`='X' then 'true' else 'false' end as `DEFPA`,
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
		CAST(`LIFNR` AS NVARCHAR) AS `LIFNR`,
 	 	CAST(`EKORG` AS NVARCHAR) AS `EKORG`,
 	 	CAST(`LTSNR` AS NVARCHAR) AS `LTSNR`,
 	 	CAST(`WERKS` AS NVARCHAR) AS `WERKS`,
 	 	CAST(`PARVW` AS NVARCHAR) AS `PARVW`,
 	 	CAST(`PARZA` AS VARCHAR) AS `PARZA`,
 	 	CAST(`ERNAM` AS NVARCHAR) AS `ERNAM`,
 	 	CAST(`ERDAT` AS NVARCHAR) AS `ERDAT`,
 	 	CAST(`LIFN2` AS NVARCHAR) AS `LIFN2`,
 	 	CAST(`DEFPA` AS NVARCHAR) AS `DEFPA`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS NVARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

