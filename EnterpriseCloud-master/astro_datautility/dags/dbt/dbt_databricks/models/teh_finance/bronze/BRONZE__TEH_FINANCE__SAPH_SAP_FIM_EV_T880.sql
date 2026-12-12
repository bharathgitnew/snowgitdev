/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPH_SAP_FIM_EV_T880',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["RCOMP"]', 'STRING') AS `RCOMP`, 
 	 	try_variant_get(JSONFIELD, '$["NAME1"]', 'STRING') AS `NAME1`, 
 	 	try_variant_get(JSONFIELD, '$["CNTRY"]', 'STRING') AS `CNTRY`, 
 	 	try_variant_get(JSONFIELD, '$["NAME2"]', 'STRING') AS `NAME2`, 
 	 	try_variant_get(JSONFIELD, '$["LANGU"]', 'STRING') AS `LANGU`, 
 	 	try_variant_get(JSONFIELD, '$["STRET"]', 'STRING') AS `STRET`, 
 	 	try_variant_get(JSONFIELD, '$["POBOX"]', 'STRING') AS `POBOX`, 
 	 	try_variant_get(JSONFIELD, '$["PSTLC"]', 'STRING') AS `PSTLC`, 
 	 	try_variant_get(JSONFIELD, '$["CITY"]', 'STRING') AS `CITY`, 
 	 	try_variant_get(JSONFIELD, '$["CURR"]', 'STRING') AS `CURR`, 
 	 	try_variant_get(JSONFIELD, '$["MODCP"]', 'STRING') AS `MODCP`, 
 	 	try_variant_get(JSONFIELD, '$["GLSIP"]', 'STRING') AS `GLSIP`, 
 	 	try_variant_get(JSONFIELD, '$["RESTA"]', 'STRING') AS `RESTA`, 
 	 	try_variant_get(JSONFIELD, '$["RFORM"]', 'STRING') AS `RFORM`, 
 	 	try_variant_get(JSONFIELD, '$["ZWEIG"]', 'STRING') AS `ZWEIG`, 
 	 	try_variant_get(JSONFIELD, '$["MCOMP"]', 'STRING') AS `MCOMP`, 
 	 	try_variant_get(JSONFIELD, '$["MCLNT"]', 'STRING') AS `MCLNT`, 
 	 	try_variant_get(JSONFIELD, '$["LCCOMP"]', 'STRING') AS `LCCOMP`, 
 	 	try_variant_get(JSONFIELD, '$["STRT2"]', 'STRING') AS `STRT2`, 
 	 	try_variant_get(JSONFIELD, '$["INDPO"]', 'STRING') AS `INDPO`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_FIM_EV_T880') }}
	WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_FIM_EV_T880') }})
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY RCOMP ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
	SELECT 
		`RCOMP`, 
 	 	`NAME1`, 
 	 	`CNTRY`, 
 	 	`NAME2`, 
 	 	`LANGU`, 
 	 	`STRET`, 
 	 	`POBOX`, 
 	 	`PSTLC`, 
 	 	`CITY`, 
 	 	`CURR`, 
 	 	`MODCP`, 
 	 	`GLSIP`, 
 	 	`RESTA`, 
 	 	`RFORM`, 
 	 	`ZWEIG`, 
 	 	`MCOMP`, 
 	 	`MCLNT`, 
 	 	`LCCOMP`, 
 	 	`STRT2`, 
 	 	`INDPO`, 
 	 	`DELFLAG`, 
 	 	`CDCHANGENR`, 
 	 	`PSL_INSDATE`, 
 	 	`PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH -- Adds column to table on full refresh.
	from source_data
	),
	
	type_data as (
	SELECT
		CAST(`RCOMP` AS NVARCHAR) AS `RCOMP`, 
 	 	CAST(`NAME1` AS NVARCHAR) AS `NAME1`, 
 	 	CAST(`CNTRY` AS NVARCHAR) AS `CNTRY`, 
 	 	CAST(`NAME2` AS NVARCHAR) AS `NAME2`, 
 	 	CAST(`LANGU` AS NVARCHAR) AS `LANGU`, 
 	 	CAST(`STRET` AS NVARCHAR) AS `STRET`, 
 	 	CAST(`POBOX` AS NVARCHAR) AS `POBOX`, 
 	 	CAST(`PSTLC` AS NVARCHAR) AS `PSTLC`, 
 	 	CAST(`CITY` AS NVARCHAR) AS `CITY`, 
 	 	CAST(`CURR` AS NVARCHAR) AS `CURR`, 
 	 	CAST(`MODCP` AS NVARCHAR) AS `MODCP`, 
 	 	CAST(`GLSIP` AS NVARCHAR) AS `GLSIP`, 
 	 	CAST(`RESTA` AS NVARCHAR) AS `RESTA`, 
 	 	CAST(`RFORM` AS NVARCHAR) AS `RFORM`, 
 	 	CAST(`ZWEIG` AS NVARCHAR) AS `ZWEIG`, 
 	 	CAST(`MCOMP` AS NVARCHAR) AS `MCOMP`, 
 	 	CAST(`MCLNT` AS VARCHAR) AS `MCLNT`, 
 	 	CAST(`LCCOMP` AS NVARCHAR) AS `LCCOMP`, 
 	 	CAST(`STRT2` AS NVARCHAR) AS `STRT2`, 
 	 	CAST(`INDPO` AS NVARCHAR) AS `INDPO`, 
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

