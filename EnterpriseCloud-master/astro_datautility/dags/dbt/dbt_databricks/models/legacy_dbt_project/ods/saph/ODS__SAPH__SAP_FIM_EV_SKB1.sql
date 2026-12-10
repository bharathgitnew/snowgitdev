/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAP_FIM_EV_SKB1',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`, 
 	 	try_variant_get(JSONFIELD, '$["SAKNR"]', 'STRING') AS `SAKNR`, 
 	 	try_variant_get(JSONFIELD, '$["BEGRU"]', 'STRING') AS `BEGRU`, 
 	 	try_variant_get(JSONFIELD, '$["BUSAB"]', 'STRING') AS `BUSAB`, 
 	 	try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS `ERDAT`, 
 	 	try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS `ERNAM`, 
 	 	try_variant_get(JSONFIELD, '$["MITKZ"]', 'STRING') AS `MITKZ`, 
 	 	try_variant_get(JSONFIELD, '$["WMETH"]', 'STRING') AS `WMETH`, 
 	 	try_variant_get(JSONFIELD, '$["XINTB"]', 'STRING') AS `XINTB`, 
 	 	try_variant_get(JSONFIELD, '$["XKRES"]', 'STRING') AS `XKRES`, 
 	 	try_variant_get(JSONFIELD, '$["XLOEB"]', 'STRING') AS `XLOEB`, 
 	 	try_variant_get(JSONFIELD, '$["XNKON"]', 'STRING') AS `XNKON`, 
 	 	try_variant_get(JSONFIELD, '$["XOPVW"]', 'STRING') AS `XOPVW`, 
 	 	try_variant_get(JSONFIELD, '$["XSPEB"]', 'STRING') AS `XSPEB`, 
 	 	try_variant_get(JSONFIELD, '$["XMITK"]', 'STRING') AS `XMITK`, 
 	 	try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS `WAERS`, 
 	 	try_variant_get(JSONFIELD, '$["XSALH"]', 'STRING') AS `XSALH`, 
 	 	try_variant_get(JSONFIELD, '$["MWSKZ"]', 'STRING') AS `MWSKZ`, 
 	 	try_variant_get(JSONFIELD, '$["XMWNO"]', 'STRING') AS `XMWNO`, 
 	 	try_variant_get(JSONFIELD, '$["ZUAWA"]', 'STRING') AS `ZUAWA`, 
 	 	try_variant_get(JSONFIELD, '$["FSTAG"]', 'STRING') AS `FSTAG`, 
 	 	try_variant_get(JSONFIELD, '$["ALTKT"]', 'STRING') AS `ALTKT`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_FIM_EV_SKB1') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_FIM_EV_SKB1') }})
	),
	
	transform_data as (
	SELECT 
		`BUKRS`, 
 	 	`SAKNR`, 
 	 	`BEGRU`, 
 	 	`BUSAB`, 
 	 	`ERDAT`, 
 	 	`ERNAM`, 
 	 	`MITKZ`, 
 	 	`WMETH`, 
 	 	`XINTB`, 
 	 	`XKRES`, 
 	 	`XLOEB`, 
 	 	`XNKON`, 
 	 	`XOPVW`, 
 	 	`XSPEB`, 
 	 	`XMITK`, 
 	 	`WAERS`, 
 	 	`XSALH`, 
 	 	`MWSKZ`, 
 	 	`XMWNO`, 
 	 	`ZUAWA`, 
 	 	`FSTAG`, 
 	 	`ALTKT`, 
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
 	 	CAST(`SAKNR` AS NVARCHAR) AS `SAKNR`, 
 	 	CAST(`BEGRU` AS NVARCHAR) AS `BEGRU`, 
 	 	CAST(`BUSAB` AS NVARCHAR) AS `BUSAB`, 
 	 	CAST(`ERDAT` AS TIMESTAMP) AS `ERDAT`, 
 	 	CAST(`ERNAM` AS NVARCHAR) AS `ERNAM`, 
 	 	CAST(`MITKZ` AS NVARCHAR) AS `MITKZ`, 
 	 	CAST(`WMETH` AS NVARCHAR) AS `WMETH`, 
 	 	CAST(`XINTB` AS NVARCHAR) AS `XINTB`, 
 	 	CAST(`XKRES` AS NVARCHAR) AS `XKRES`, 
 	 	CAST(`XLOEB` AS NVARCHAR) AS `XLOEB`, 
 	 	CAST(`XNKON` AS NVARCHAR) AS `XNKON`, 
 	 	CAST(`XOPVW` AS NVARCHAR) AS `XOPVW`, 
 	 	CAST(`XSPEB` AS NVARCHAR) AS `XSPEB`, 
 	 	CAST(`XMITK` AS NVARCHAR) AS `XMITK`, 
 	 	CAST(`WAERS` AS NVARCHAR) AS `WAERS`, 
 	 	CAST(`XSALH` AS NVARCHAR) AS `XSALH`, 
 	 	CAST(`MWSKZ` AS NVARCHAR) AS `MWSKZ`, 
 	 	CAST(`XMWNO` AS NVARCHAR) AS `XMWNO`, 
 	 	CAST(`ZUAWA` AS NVARCHAR) AS `ZUAWA`, 
 	 	CAST(`FSTAG` AS NVARCHAR) AS `FSTAG`, 
 	 	CAST(`ALTKT` AS NVARCHAR) AS `ALTKT`, 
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