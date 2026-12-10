/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='SAP_US_FIT_EV_FAAT_YDDA',
    	  unique_key = ['BUKRS',
    'ANLN1',
    'ANLN2',
    'GJAHR',
    'AFABE'],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`, 
 	 	try_variant_get(JSONFIELD, '$["ANLN1"]', 'STRING') AS `ANLN1`, 
 	 	try_variant_get(JSONFIELD, '$["ANLN2"]', 'STRING') AS `ANLN2`, 
 	 	try_variant_get(JSONFIELD, '$["GJAHR"]', 'STRING') AS `GJAHR`, 
 	 	try_variant_get(JSONFIELD, '$["AFABE"]', 'STRING') AS `AFABE`, 
 	 	try_variant_get(JSONFIELD, '$["XAFAR"]', 'STRING') AS `XAFAR`, 
 	 	try_variant_get(JSONFIELD, '$["NDABJ"]', 'STRING') AS `NDABJ`, 
 	 	try_variant_get(JSONFIELD, '$["NDABP"]', 'STRING') AS `NDABP`, 
 	 	try_variant_get(JSONFIELD, '$["ANDSJ"]', 'STRING') AS `ANDSJ`, 
 	 	try_variant_get(JSONFIELD, '$["ANDSP"]', 'STRING') AS `ANDSP`, 
 	 	try_variant_get(JSONFIELD, '$["RSTCK"]', 'STRING') AS `RSTCK`, 
 	 	try_variant_get(JSONFIELD, '$["MIG_SOURCE"]', 'STRING') AS `MIG_SOURCE`, 
 	 	try_variant_get(JSONFIELD, '$["PERFY_IN_FY"]', 'STRING') AS `PERFY_IN_FY`, 
 	 	try_variant_get(JSONFIELD, '$["NDABP_IN_FY"]', 'STRING') AS `NDABP_IN_FY`, 
 	 	try_variant_get(JSONFIELD, '$["ANDSP_IN_FY"]', 'STRING') AS `ANDSP_IN_FY`, 
 	 	try_variant_get(JSONFIELD, '$["UNITS_IN_FY"]', 'STRING') AS `UNITS_IN_FY`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_US_FIT_EV_FAAT_YDDA') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING'),try_variant_get(JSONFIELD, '$["ANLN1"]', 'STRING'),try_variant_get(JSONFIELD, '$["ANLN2"]', 'STRING'),try_variant_get(JSONFIELD, '$["GJAHR"]', 'STRING'),try_variant_get(JSONFIELD, '$["AFABE"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),
	
	transform_data as (
	SELECT 
		`BUKRS`, 
 	 	`ANLN1`, 
 	 	`ANLN2`, 
 	 	`GJAHR`, 
 	 	`AFABE`, 
 	 	`XAFAR`, 
 	 	`NDABJ`, 
 	 	`NDABP`, 
 	 	`ANDSJ`, 
 	 	`ANDSP`, 
 	 	`RSTCK`, 
 	 	`MIG_SOURCE`, 
 	 	`PERFY_IN_FY`, 
 	 	`NDABP_IN_FY`, 
 	 	`ANDSP_IN_FY`, 
 	 	`UNITS_IN_FY`, 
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
 	 	CAST(`GJAHR` AS VARCHAR) AS `GJAHR`, 
 	 	CAST(`AFABE` AS VARCHAR) AS `AFABE`, 
 	 	CAST(`XAFAR` AS VARCHAR) AS `XAFAR`, 
 	 	CAST(`NDABJ` AS VARCHAR) AS `NDABJ`, 
 	 	CAST(`NDABP` AS VARCHAR) AS `NDABP`, 
 	 	CAST(`ANDSJ` AS VARCHAR) AS `ANDSJ`, 
 	 	CAST(`ANDSP` AS VARCHAR) AS `ANDSP`, 
 	 	CAST(`RSTCK` AS DOUBLE) AS `RSTCK`, 
 	 	CAST(`MIG_SOURCE` AS NVARCHAR) AS `MIG_SOURCE`, 
 	 	CAST(`PERFY_IN_FY` AS VARCHAR) AS `PERFY_IN_FY`, 
 	 	CAST(`NDABP_IN_FY` AS VARCHAR) AS `NDABP_IN_FY`, 
 	 	CAST(`ANDSP_IN_FY` AS VARCHAR) AS `ANDSP_IN_FY`, 
 	 	CAST(`UNITS_IN_FY` AS DOUBLE) AS `UNITS_IN_FY`, 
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