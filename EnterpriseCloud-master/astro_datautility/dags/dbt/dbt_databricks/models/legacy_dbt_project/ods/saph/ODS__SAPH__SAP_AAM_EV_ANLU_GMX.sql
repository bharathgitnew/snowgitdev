/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_AAM_EV_ANLU_GMX',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`, 
 	 	try_variant_get(JSONFIELD, '$["ANLN1"]', 'STRING') AS `ANLN1`, 
 	 	try_variant_get(JSONFIELD, '$["ANLN2"]', 'STRING') AS `ANLN2`, 
 	 	try_variant_get(JSONFIELD, '$["ZZFEEKBN"]', 'STRING') AS `ZZFEEKBN`, 
 	 	try_variant_get(JSONFIELD, '$["ZZLIFNR"]', 'STRING') AS `ZZLIFNR`, 
 	 	try_variant_get(JSONFIELD, '$["ZZLEASEFEE"]', 'STRING') AS `ZZLEASEFEE`, 
 	 	try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS `WAERS`, 
 	 	try_variant_get(JSONFIELD, '$["ZZDATBI"]', 'STRING') AS `ZZDATBI`, 
 	 	try_variant_get(JSONFIELD, '$["ZZDATAB"]', 'STRING') AS `ZZDATAB`, 
 	 	try_variant_get(JSONFIELD, '$["ZZCOUNT"]', 'STRING') AS `ZZCOUNT`, 
 	 	try_variant_get(JSONFIELD, '$["ZZCOMMENT"]', 'STRING') AS `ZZCOMMENT`, 
 	 	try_variant_get(JSONFIELD, '$["ZZADDRESS1"]', 'STRING') AS `ZZADDRESS1`, 
 	 	try_variant_get(JSONFIELD, '$["ZZADDRESS2"]', 'STRING') AS `ZZADDRESS2`, 
 	 	try_variant_get(JSONFIELD, '$["ZZADDRESS3"]', 'STRING') AS `ZZADDRESS3`, 
 	 	try_variant_get(JSONFIELD, '$["ZZCONDTION"]', 'STRING') AS `ZZCONDTION`, 
 	 	try_variant_get(JSONFIELD, '$["ZZPOSTCD"]', 'STRING') AS `ZZPOSTCD`, 
 	 	try_variant_get(JSONFIELD, '$["ZZLOANER"]', 'STRING') AS `ZZLOANER`, 
 	 	try_variant_get(JSONFIELD, '$["ZZLOANBUKACD"]', 'STRING') AS `ZZLOANBUKACD`, 
 	 	try_variant_get(JSONFIELD, '$["ZZCAPSNO"]', 'STRING') AS `ZZCAPSNO`, 
 	 	try_variant_get(JSONFIELD, '$["ZZOLDASSETNO"]', 'STRING') AS `ZZOLDASSETNO`, 
 	 	try_variant_get(JSONFIELD, '$["ZZRINGINO"]', 'STRING') AS `ZZRINGINO`, 
 	 	try_variant_get(JSONFIELD, '$["ZZYOBI1"]', 'STRING') AS `ZZYOBI1`, 
 	 	try_variant_get(JSONFIELD, '$["ZZYOBI2"]', 'STRING') AS `ZZYOBI2`, 
 	 	try_variant_get(JSONFIELD, '$["ZZYOBI3"]', 'STRING') AS `ZZYOBI3`, 
 	 	try_variant_get(JSONFIELD, '$["ZZYOBI4"]', 'STRING') AS `ZZYOBI4`, 
 	 	try_variant_get(JSONFIELD, '$["ZZYOBI5"]', 'STRING') AS `ZZYOBI5`, 
 	 	try_variant_get(JSONFIELD, '$["DUMMY_FAA_MD_EEW_PS"]', 'STRING') AS `DUMMY_FAA_MD_EEW_PS`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_AAM_EV_ANLU_GMX') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_AAM_EV_ANLU_GMX') }})
	),
	
	transform_data as (
	SELECT 
		`BUKRS`, 
 	 	`ANLN1`, 
 	 	`ANLN2`, 
 	 	`ZZFEEKBN`, 
 	 	`ZZLIFNR`, 
 	 	`ZZLEASEFEE`, 
 	 	`WAERS`, 
 	 	`ZZDATBI`, 
 	 	`ZZDATAB`, 
 	 	`ZZCOUNT`, 
 	 	`ZZCOMMENT`, 
 	 	`ZZADDRESS1`, 
 	 	`ZZADDRESS2`, 
 	 	`ZZADDRESS3`, 
 	 	`ZZCONDTION`, 
 	 	`ZZPOSTCD`, 
 	 	`ZZLOANER`, 
 	 	`ZZLOANBUKACD`, 
 	 	`ZZCAPSNO`, 
 	 	`ZZOLDASSETNO`, 
 	 	`ZZRINGINO`, 
 	 	`ZZYOBI1`, 
 	 	`ZZYOBI2`, 
 	 	`ZZYOBI3`, 
 	 	`ZZYOBI4`, 
 	 	`ZZYOBI5`, 
 	 	`DUMMY_FAA_MD_EEW_PS`, 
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
		CAST(`BUKRS` AS NVARCHAR) AS `BUKRS`, 
 	 	CAST(`ANLN1` AS NVARCHAR) AS `ANLN1`, 
 	 	CAST(`ANLN2` AS NVARCHAR) AS `ANLN2`, 
 	 	CAST(`ZZFEEKBN` AS NVARCHAR) AS `ZZFEEKBN`, 
 	 	CAST(`ZZLIFNR` AS NVARCHAR) AS `ZZLIFNR`, 
 	 	CAST(`ZZLEASEFEE` AS DOUBLE) AS `ZZLEASEFEE`, 
 	 	CAST(`WAERS` AS NVARCHAR) AS `WAERS`, 
 	 	CAST(`ZZDATBI` AS TIMESTAMP) AS `ZZDATBI`, 
 	 	CAST(`ZZDATAB` AS TIMESTAMP) AS `ZZDATAB`, 
 	 	CAST(`ZZCOUNT` AS NVARCHAR) AS `ZZCOUNT`, 
 	 	CAST(`ZZCOMMENT` AS NVARCHAR) AS `ZZCOMMENT`, 
 	 	CAST(`ZZADDRESS1` AS NVARCHAR) AS `ZZADDRESS1`, 
 	 	CAST(`ZZADDRESS2` AS NVARCHAR) AS `ZZADDRESS2`, 
 	 	CAST(`ZZADDRESS3` AS NVARCHAR) AS `ZZADDRESS3`, 
 	 	CAST(`ZZCONDTION` AS NVARCHAR) AS `ZZCONDTION`, 
 	 	CAST(`ZZPOSTCD` AS NVARCHAR) AS `ZZPOSTCD`, 
 	 	CAST(`ZZLOANER` AS NVARCHAR) AS `ZZLOANER`, 
 	 	CAST(`ZZLOANBUKACD` AS NVARCHAR) AS `ZZLOANBUKACD`, 
 	 	CAST(`ZZCAPSNO` AS NVARCHAR) AS `ZZCAPSNO`, 
 	 	CAST(`ZZOLDASSETNO` AS NVARCHAR) AS `ZZOLDASSETNO`, 
 	 	CAST(`ZZRINGINO` AS NVARCHAR) AS `ZZRINGINO`, 
 	 	CAST(`ZZYOBI1` AS NVARCHAR) AS `ZZYOBI1`, 
 	 	CAST(`ZZYOBI2` AS NVARCHAR) AS `ZZYOBI2`, 
 	 	CAST(`ZZYOBI3` AS NVARCHAR) AS `ZZYOBI3`, 
 	 	CAST(`ZZYOBI4` AS NVARCHAR) AS `ZZYOBI4`, 
 	 	CAST(`ZZYOBI5` AS NVARCHAR) AS `ZZYOBI5`, 
 	 	CAST(`DUMMY_FAA_MD_EEW_PS` AS NVARCHAR) AS `DUMMY_FAA_MD_EEW_PS`, 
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