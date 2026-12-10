

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='insert_overwrite',
	  alias='SAP_ZZM_EV_BUT020_GMX',
	  transient=false,
	  enabled=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["PARTNER"]', 'STRING') AS `PARTNER`,
 	 	try_variant_get(JSONFIELD, '$["ADDRNUMBER"]', 'STRING') AS `ADDRNUMBER`,
 	 	try_variant_get(JSONFIELD, '$["XDFADR"]', 'STRING') AS `XDFADR`,
 	 	try_variant_get(JSONFIELD, '$["MOVE_ADDR"]', 'STRING') AS `MOVEADDR`,
 	 	try_variant_get(JSONFIELD, '$["DATE_FROM"]', 'STRING') AS `DATEFROM`,
 	 	try_variant_get(JSONFIELD, '$["ADDRESS_GUID"]', 'STRING') AS `ADDRESSGUID`,
 	 	try_variant_get(JSONFIELD, '$["ADDR_VALID_FROM"]', 'STRING') AS `ADDRVALIDFROM`,
 	 	try_variant_get(JSONFIELD, '$["ADDR_VALID_TO"]', 'STRING') AS `ADDRVALIDTO`,
 	 	try_variant_get(JSONFIELD, '$["ADDR_MOVE_DATE"]', 'STRING') AS `ADDRMOVEDATE`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_ZZM_EV_BUT020_GMX') }}
	    WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_ZZM_EV_BUT020_GMX') }})
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`PARTNER`,
 	 	`ADDRNUMBER`,
 	 	CASE WHEN `XDFADR`='X' THEN 'true' ELSE 'false' END AS `XDFADR`,
 	 	COALESCE(`MOVEADDR`,'') AS `MOVEADDR`,
 	 	REGEXP_REPLACE(try_to_date(`DATEFROM`),'-','') AS `DATEFROM`,
 	 	substr(lower(`ADDRESSGUID`),1,8) || '-' || substr(lower(`ADDRESSGUID`),9,4) || '-' || substr(lower(`ADDRESSGUID`),13,4) || '-' || substr(lower(`ADDRESSGUID`),17,4) || '-' || substr(lower(`ADDRESSGUID`),21) as `ADDRESSGUID`,
 	 	`ADDRVALIDFROM`,
 	 	`ADDRVALIDTO`,
 	 	`ADDRMOVEDATE`,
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
		CAST(`PARTNER` AS NVARCHAR) AS `PARTNER`,
 	 	CAST(`ADDRNUMBER` AS NVARCHAR) AS `ADDRNUMBER`,
 	 	CAST(`XDFADR` AS NVARCHAR) AS `XDFADR`,
 	 	CAST(`MOVEADDR` AS NVARCHAR) AS `MOVEADDR`,
 	 	CAST(`DATEFROM` AS NVARCHAR) AS `DATEFROM`,
 	 	CAST(`ADDRESSGUID` AS NVARCHAR) AS `ADDRESSGUID`,
 	 	CAST(`ADDRVALIDFROM` AS DOUBLE) AS `ADDRVALIDFROM`,
 	 	CAST(`ADDRVALIDTO` AS DOUBLE) AS `ADDRVALIDTO`,
 	 	CAST(`ADDRMOVEDATE` AS DOUBLE) AS `ADDRMOVEDATE`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS NVARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

