

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='insert_overwrite',
	  alias='SAP_SDT_EV_VBBE_GMX',
	  transient=false,
	  enabled=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING') AS `VBELN`,
 	 	try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING') AS `POSNR`,
 	 	try_variant_get(JSONFIELD, '$["ETENR"]', 'STRING') AS `ETENR`,
 	 	try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS `MATNR`,
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`,
 	 	try_variant_get(JSONFIELD, '$["BERID"]', 'STRING') AS `BERID`,
 	 	try_variant_get(JSONFIELD, '$["MBDAT"]', 'STRING') AS `MBDAT`,
 	 	try_variant_get(JSONFIELD, '$["LGORT"]', 'STRING') AS `LGORT`,
 	 	try_variant_get(JSONFIELD, '$["CHARG"]', 'STRING') AS `CHARG`,
 	 	try_variant_get(JSONFIELD, '$["VBTYP"]', 'STRING') AS `VBTYP`,
 	 	try_variant_get(JSONFIELD, '$["BDART"]', 'STRING') AS `BDART`,
 	 	try_variant_get(JSONFIELD, '$["PLART"]', 'STRING') AS `PLART`,
 	 	try_variant_get(JSONFIELD, '$["OMENG"]', 'STRING') AS `OMENG`,
 	 	try_variant_get(JSONFIELD, '$["MEINS"]', 'STRING') AS `MEINS`,
 	 	try_variant_get(JSONFIELD, '$["VMENG"]', 'STRING') AS `VMENG`,
 	 	try_variant_get(JSONFIELD, '$["VBELE"]', 'STRING') AS `VBELE`,
 	 	try_variant_get(JSONFIELD, '$["POSNE"]', 'STRING') AS `POSNE`,
 	 	try_variant_get(JSONFIELD, '$["AWAHR"]', 'STRING') AS `AWAHR`,
 	 	try_variant_get(JSONFIELD, '$["AUART"]', 'STRING') AS `AUART`,
 	 	try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING') AS `KUNNR`,
 	 	try_variant_get(JSONFIELD, '$["KNTTP"]', 'STRING') AS `KNTTP`,
 	 	try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING') AS `SOBKZ`,
 	 	try_variant_get(JSONFIELD, '$["PSPEL"]', 'STRING') AS `PSPEL`,
 	 	try_variant_get(JSONFIELD, '$["KZBWS"]', 'STRING') AS `KZBWS`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_SDT_EV_VBBE_GMX') }}
	    WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_SDT_EV_VBBE_GMX') }})
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`VBELN`,
		LPAD(coalesce(`POSNR`,'', 0),6,'0') as `POSNR`,
 	 	LPAD(`ETENR`,4,'0') AS `ETENR`,
 	 	`MATNR`,
 	 	`WERKS`,
 	 	`BERID`,
 	 	`MBDAT`,
 	 	COALESCE(`LGORT`,'') AS `LGORT`,
 	 	`CHARG`,
 	 	`VBTYP`,
 	 	`BDART`,
 	 	`PLART`,
 	 	`OMENG`,
 	 	`MEINS`,
 	 	`VMENG`,
 	 	COALESCE(`VBELE`,'') AS `VBELE`,
		LPAD(coalesce(`POSNE`,'', 0),6,'0') as `POSNE`,
 	 	LPAD(`AWAHR`,3,'0') AS `AWAHR`,
 	 	COALESCE(`AUART`,'') AS `AUART`,
 	 	COALESCE(`KUNNR`,'') AS `KUNNR`,
 	 	COALESCE(`KNTTP`,'') AS `KNTTP`,
 	 	COALESCE(`SOBKZ`,'') AS `SOBKZ`,
 	 	`PSPEL`,
 	 	`KZBWS`,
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
		CAST(`VBELN` AS NVARCHAR) AS `VBELN`,
 	 	CAST(`POSNR` AS VARCHAR) AS `POSNR`,
 	 	CAST(`ETENR` AS VARCHAR) AS `ETENR`,
 	 	CAST(`MATNR` AS NVARCHAR) AS `MATNR`,
 	 	CAST(`WERKS` AS NVARCHAR) AS `WERKS`,
 	 	CAST(`BERID` AS NVARCHAR) AS `BERID`,
 	 	CAST(`MBDAT` AS TIMESTAMP) AS `MBDAT`,
 	 	CAST(`LGORT` AS NVARCHAR) AS `LGORT`,
 	 	CAST(`CHARG` AS NVARCHAR) AS `CHARG`,
 	 	CAST(`VBTYP` AS NVARCHAR) AS `VBTYP`,
 	 	CAST(`BDART` AS NVARCHAR) AS `BDART`,
 	 	CAST(`PLART` AS NVARCHAR) AS `PLART`,
 	 	CAST(`OMENG` AS DOUBLE) AS `OMENG`,
 	 	CAST(`MEINS` AS NVARCHAR) AS `MEINS`,
 	 	CAST(`VMENG` AS DOUBLE) AS `VMENG`,
 	 	CAST(`VBELE` AS NVARCHAR) AS `VBELE`,
 	 	CAST(`POSNE` AS VARCHAR) AS `POSNE`,
 	 	CAST(`AWAHR` AS VARCHAR) AS `AWAHR`,
 	 	CAST(`AUART` AS NVARCHAR) AS `AUART`,
 	 	CAST(`KUNNR` AS NVARCHAR) AS `KUNNR`,
 	 	CAST(`KNTTP` AS NVARCHAR) AS `KNTTP`,
 	 	CAST(`SOBKZ` AS NVARCHAR) AS `SOBKZ`,
 	 	CAST(`PSPEL` AS VARCHAR) AS `PSPEL`,
 	 	CAST(`KZBWS` AS NVARCHAR) AS `KZBWS`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS NVARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

