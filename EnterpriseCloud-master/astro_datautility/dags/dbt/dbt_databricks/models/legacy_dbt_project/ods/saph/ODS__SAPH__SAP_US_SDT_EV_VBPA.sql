/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='SAP_US_SDT_EV_VBPA',
    	  unique_key = ['VBELN',
    'POSNR',
    'PARVW'],
    	  transient=false,
		  tags = ['on_demand']	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING') AS `VBELN`, 
 	 	try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING') AS `POSNR`, 
 	 	try_variant_get(JSONFIELD, '$["PARVW"]', 'STRING') AS `PARVW`, 
 	 	try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING') AS `KUNNR`, 
 	 	try_variant_get(JSONFIELD, '$["LIFNR"]', 'STRING') AS `LIFNR`, 
 	 	try_variant_get(JSONFIELD, '$["PERNR"]', 'STRING') AS `PERNR`, 
 	 	try_variant_get(JSONFIELD, '$["PARNR"]', 'STRING') AS `PARNR`, 
 	 	try_variant_get(JSONFIELD, '$["ADRNR"]', 'STRING') AS `ADRNR`, 
 	 	try_variant_get(JSONFIELD, '$["ABLAD"]', 'STRING') AS `ABLAD`, 
 	 	try_variant_get(JSONFIELD, '$["LAND1"]', 'STRING') AS `LAND1`, 
 	 	try_variant_get(JSONFIELD, '$["ADRDA"]', 'STRING') AS `ADRDA`, 
 	 	try_variant_get(JSONFIELD, '$["XCPDK"]', 'STRING') AS `XCPDK`, 
 	 	try_variant_get(JSONFIELD, '$["HITYP"]', 'STRING') AS `HITYP`, 
 	 	try_variant_get(JSONFIELD, '$["PRFRE"]', 'STRING') AS `PRFRE`, 
 	 	try_variant_get(JSONFIELD, '$["BOKRE"]', 'STRING') AS `BOKRE`, 
 	 	try_variant_get(JSONFIELD, '$["HISTUNR"]', 'STRING') AS `HISTUNR`, 
 	 	try_variant_get(JSONFIELD, '$["KNREF"]', 'STRING') AS `KNREF`, 
 	 	try_variant_get(JSONFIELD, '$["LZONE"]', 'STRING') AS `LZONE`, 
 	 	try_variant_get(JSONFIELD, '$["HZUOR"]', 'STRING') AS `HZUOR`, 
 	 	try_variant_get(JSONFIELD, '$["STCEG"]', 'STRING') AS `STCEG`, 
 	 	try_variant_get(JSONFIELD, '$["PARVW_FF"]', 'STRING') AS `PARVW_FF`, 
 	 	try_variant_get(JSONFIELD, '$["ADRNP"]', 'STRING') AS `ADRNP`, 
 	 	try_variant_get(JSONFIELD, '$["KALE"]', 'STRING') AS `KALE`, 
 	 	try_variant_get(JSONFIELD, '$["_DATAAGING"]', 'STRING') AS `_DATAAGING`, 
 	 	try_variant_get(JSONFIELD, '$["DUMMY_SDDOCPARTNER_INCL_EEW_PS"]', 'STRING') AS `DUMMY_SDDOCPARTNER_INCL_EEW_PS`, 
 	 	try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS `ERDAT`, 
 	 	try_variant_get(JSONFIELD, '$["AEDAT"]', 'STRING') AS `AEDAT`, 
 	 	try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING') AS `VKORG`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_US_SDT_EV_VBPA') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING'),try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["PARVW"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),
	
	transform_data as (
	SELECT 
		`VBELN`, 
 	 	`POSNR`, 
 	 	`PARVW`, 
 	 	`KUNNR`, 
 	 	`LIFNR`, 
 	 	`PERNR`, 
 	 	`PARNR`, 
 	 	`ADRNR`, 
 	 	`ABLAD`, 
 	 	`LAND1`, 
 	 	`ADRDA`, 
 	 	`XCPDK`, 
 	 	`HITYP`, 
 	 	`PRFRE`, 
 	 	`BOKRE`, 
 	 	`HISTUNR`, 
 	 	`KNREF`, 
 	 	`LZONE`, 
 	 	`HZUOR`, 
 	 	`STCEG`, 
 	 	`PARVW_FF`, 
 	 	`ADRNP`, 
 	 	`KALE`, 
 	 	`_DATAAGING`, 
 	 	`DUMMY_SDDOCPARTNER_INCL_EEW_PS`, 
 	 	`ERDAT`, 
 	 	`AEDAT`, 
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
 	 	CAST(`PARVW` AS NVARCHAR) AS `PARVW`, 
 	 	CAST(`KUNNR` AS NVARCHAR) AS `KUNNR`, 
 	 	CAST(`LIFNR` AS NVARCHAR) AS `LIFNR`, 
 	 	CAST(`PERNR` AS VARCHAR) AS `PERNR`, 
 	 	CAST(`PARNR` AS VARCHAR) AS `PARNR`, 
 	 	CAST(`ADRNR` AS NVARCHAR) AS `ADRNR`, 
 	 	CAST(`ABLAD` AS NVARCHAR) AS `ABLAD`, 
 	 	CAST(`LAND1` AS NVARCHAR) AS `LAND1`, 
 	 	CAST(`ADRDA` AS NVARCHAR) AS `ADRDA`, 
 	 	CAST(`XCPDK` AS NVARCHAR) AS `XCPDK`, 
 	 	CAST(`HITYP` AS NVARCHAR) AS `HITYP`, 
 	 	CAST(`PRFRE` AS NVARCHAR) AS `PRFRE`, 
 	 	CAST(`BOKRE` AS NVARCHAR) AS `BOKRE`, 
 	 	CAST(`HISTUNR` AS VARCHAR) AS `HISTUNR`, 
 	 	CAST(`KNREF` AS NVARCHAR) AS `KNREF`, 
 	 	CAST(`LZONE` AS NVARCHAR) AS `LZONE`, 
 	 	CAST(`HZUOR` AS VARCHAR) AS `HZUOR`, 
 	 	CAST(`STCEG` AS NVARCHAR) AS `STCEG`, 
 	 	CAST(`PARVW_FF` AS NVARCHAR) AS `PARVW_FF`, 
 	 	CAST(`ADRNP` AS NVARCHAR) AS `ADRNP`, 
 	 	CAST(`KALE` AS NVARCHAR) AS `KALE`, 
 	 	CAST(`_DATAAGING` AS TIMESTAMP) AS `_DATAAGING`, 
 	 	CAST(`DUMMY_SDDOCPARTNER_INCL_EEW_PS` AS NVARCHAR) AS `DUMMY_SDDOCPARTNER_INCL_EEW_PS`, 
 	 	CAST(`ERDAT` AS TIMESTAMP) AS `ERDAT`, 
 	 	CAST(`AEDAT` AS TIMESTAMP) AS `AEDAT`, 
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