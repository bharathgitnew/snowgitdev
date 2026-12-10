

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='insert_overwrite',
	  alias='SAP_SDM_EV_DD07T_GMX',
	  transient=false,
	  enabled=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["DOMNAME"]', 'STRING') AS `DOMNAME`,
 	 	try_variant_get(JSONFIELD, '$["DDLANGUAGE"]', 'STRING') AS `DDLANGUAGE`,
 	 	try_variant_get(JSONFIELD, '$["AS4LOCAL"]', 'STRING') AS `AS4LOCAL`,
 	 	try_variant_get(JSONFIELD, '$["VALPOS"]', 'STRING') AS `VALPOS`,
 	 	try_variant_get(JSONFIELD, '$["AS4VERS"]', 'STRING') AS `AS4VERS`,
 	 	try_variant_get(JSONFIELD, '$["DDTEXT"]', 'STRING') AS `DDTEXT`,
 	 	try_variant_get(JSONFIELD, '$["DOMVALUE_L"]', 'STRING') AS `DOMVALUE_L`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_SDM_EV_DD07T_GMX') }}
	    WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_SDM_EV_DD07T_GMX') }})  
		AND try_variant_get(JSONFIELD, '$["DDLANGUAGE"]', 'STRING')='EN' --Changes as a part of GMX migration
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`DOMNAME`,
 	 	`DDLANGUAGE`,
 	 	`AS4LOCAL`,
 	 	`VALPOS`,
 	 	`AS4VERS`,
 	 	`DDTEXT`,
 	 	`DOMVALUE_L`,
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
		CAST(`DOMNAME` AS NVARCHAR) AS `DOMNAME`,
 	 	CAST(`DDLANGUAGE` AS NVARCHAR) AS `DDLANGUAGE`,
 	 	CAST(`AS4LOCAL` AS NVARCHAR) AS `AS4LOCAL`,
 	 	CAST(`VALPOS` AS VARCHAR) AS `VALPOS`,
 	 	CAST(`AS4VERS` AS VARCHAR) AS `AS4VERS`,
 	 	CAST(`DDTEXT` AS NVARCHAR) AS `DDTEXT`,
 	 	CAST(`DOMVALUE_L` AS NVARCHAR) AS `DOMVALUE_L`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS NVARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

