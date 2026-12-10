

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='insert_overwrite',
	  alias='SAP_MMM_EV_LFA1',
	  transient=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["LIFNR"]', 'STRING') AS `LIFNR`,
 	 	try_variant_get(JSONFIELD, '$["NAME1"]', 'STRING') AS `NAME1`,
 	 	try_variant_get(JSONFIELD, '$["NAME2"]', 'STRING') AS `NAME2`,
 	 	try_variant_get(JSONFIELD, '$["NAME3"]', 'STRING') AS `NAME3`,
 	 	try_variant_get(JSONFIELD, '$["NAME4"]', 'STRING') AS `NAME4`,
 	 	try_variant_get(JSONFIELD, '$["ADRNR"]', 'STRING') AS `ADRNR`,
 	 	try_variant_get(JSONFIELD, '$["MCOD1"]', 'STRING') AS `MCOD1`,
 	 	try_variant_get(JSONFIELD, '$["MCOD2"]', 'STRING') AS `MCOD2`,
 	 	try_variant_get(JSONFIELD, '$["MCOD3"]', 'STRING') AS `MCOD3`,
 	 	try_variant_get(JSONFIELD, '$["LAND1"]', 'STRING') AS `LAND1`,
 	 	try_variant_get(JSONFIELD, '$["ORT01"]', 'STRING') AS `ORT01`,
 	 	try_variant_get(JSONFIELD, '$["PSTLZ"]', 'STRING') AS `PSTLZ`,
 	 	try_variant_get(JSONFIELD, '$["REGIO"]', 'STRING') AS `REGIO`,
 	 	try_variant_get(JSONFIELD, '$["KTOKK"]', 'STRING') AS `KTOKK`,
 	 	try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING') AS `KUNNR`,
 	 	try_variant_get(JSONFIELD, '$["DTAWS"]', 'STRING') AS `DTAWS`,
 	 	try_variant_get(JSONFIELD, '$["SPERQ"]', 'STRING') AS `SPERQ`,
 	 	try_variant_get(JSONFIELD, '$["SPERM"]', 'STRING') AS `SPERM`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_MMM_EV_LFA1') }}
	    WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_MMM_EV_LFA1') }})
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`LIFNR`,
 	 	`NAME1`,
 	 	`NAME2`,
 	 	`NAME3`,
 	 	`NAME4`,
 	 	`ADRNR`,
 	 	`MCOD1`,
 	 	`MCOD2`,
 	 	`MCOD3`,
 	 	`LAND1`,
 	 	`ORT01`,
 	 	`PSTLZ`,
 	 	`REGIO`,
 	 	`KTOKK`,
 	 	`KUNNR`,
 	 	`DTAWS`,
 	 	`SPERQ`,
 	 	`SPERM`,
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
 	 	CAST(`NAME1` AS NVARCHAR) AS `NAME1`,
 	 	CAST(`NAME2` AS NVARCHAR) AS `NAME2`,
 	 	CAST(`NAME3` AS NVARCHAR) AS `NAME3`,
 	 	CAST(`NAME4` AS NVARCHAR) AS `NAME4`,
 	 	CAST(`ADRNR` AS NVARCHAR) AS `ADRNR`,
 	 	CAST(`MCOD1` AS NVARCHAR) AS `MCOD1`,
 	 	CAST(`MCOD2` AS NVARCHAR) AS `MCOD2`,
 	 	CAST(`MCOD3` AS NVARCHAR) AS `MCOD3`,
 	 	CAST(`LAND1` AS NVARCHAR) AS `LAND1`,
 	 	CAST(`ORT01` AS NVARCHAR) AS `ORT01`,
 	 	CAST(`PSTLZ` AS NVARCHAR) AS `PSTLZ`,
 	 	CAST(`REGIO` AS NVARCHAR) AS `REGIO`,
 	 	CAST(`KTOKK` AS NVARCHAR) AS `KTOKK`,
 	 	CAST(`KUNNR` AS NVARCHAR) AS `KUNNR`,
 	 	CAST(`DTAWS` AS NVARCHAR) AS `DTAWS`,
 	 	CAST(`SPERQ` AS NVARCHAR) AS `SPERQ`,
 	 	CAST(`SPERM` AS NVARCHAR) AS `SPERM`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS NVARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

