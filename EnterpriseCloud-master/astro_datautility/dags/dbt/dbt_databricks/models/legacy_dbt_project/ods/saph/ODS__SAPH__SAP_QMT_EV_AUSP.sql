/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='SAP_QMT_EV_AUSP',
    	  unique_key = ['OBJEK',
    'ATINN',
    'ATZHL',
    'MAFID',
    'KLART',
    'ADZHL'],
    	  transient=false	,
	  enabled=false
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["OBJEK"]', 'STRING') AS `OBJEK`, 
 	 	try_variant_get(JSONFIELD, '$["ATINN"]', 'STRING') AS `ATINN`, 
 	 	try_variant_get(JSONFIELD, '$["ATZHL"]', 'STRING') AS `ATZHL`, 
 	 	try_variant_get(JSONFIELD, '$["MAFID"]', 'STRING') AS `MAFID`, 
 	 	try_variant_get(JSONFIELD, '$["KLART"]', 'STRING') AS `KLART`, 
 	 	try_variant_get(JSONFIELD, '$["ADZHL"]', 'STRING') AS `ADZHL`, 
 	 	try_variant_get(JSONFIELD, '$["ATWRT"]', 'STRING') AS `ATWRT`, 
 	 	try_variant_get(JSONFIELD, '$["ATFLV"]', 'STRING') AS `ATFLV`, 
 	 	try_variant_get(JSONFIELD, '$["ATAWE"]', 'STRING') AS `ATAWE`, 
 	 	try_variant_get(JSONFIELD, '$["ATFLB"]', 'STRING') AS `ATFLB`, 
 	 	try_variant_get(JSONFIELD, '$["ATAW1"]', 'STRING') AS `ATAW1`, 
 	 	try_variant_get(JSONFIELD, '$["ATCOD"]', 'STRING') AS `ATCOD`, 
 	 	try_variant_get(JSONFIELD, '$["ATTLV"]', 'STRING') AS `ATTLV`, 
 	 	try_variant_get(JSONFIELD, '$["ATTLB"]', 'STRING') AS `ATTLB`, 
 	 	try_variant_get(JSONFIELD, '$["ATPRZ"]', 'STRING') AS `ATPRZ`, 
 	 	try_variant_get(JSONFIELD, '$["ATINC"]', 'STRING') AS `ATINC`, 
 	 	try_variant_get(JSONFIELD, '$["ATAUT"]', 'STRING') AS `ATAUT`, 
 	 	try_variant_get(JSONFIELD, '$["AENNR"]', 'STRING') AS `AENNR`, 
 	 	try_variant_get(JSONFIELD, '$["DATUV"]', 'STRING') AS `DATUV`, 
 	 	try_variant_get(JSONFIELD, '$["LKENZ"]', 'STRING') AS `LKENZ`, 
 	 	try_variant_get(JSONFIELD, '$["ATIMB"]', 'STRING') AS `ATIMB`, 
 	 	try_variant_get(JSONFIELD, '$["ATZIS"]', 'STRING') AS `ATZIS`, 
 	 	try_variant_get(JSONFIELD, '$["ATSRT"]', 'STRING') AS `ATSRT`, 
 	 	try_variant_get(JSONFIELD, '$["ATVGLART"]', 'STRING') AS `ATVGLART`, 
 	 	try_variant_get(JSONFIELD, '$["DATUB"]', 'STRING') AS `DATUB`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_QMT_EV_AUSP') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["OBJEK"]', 'STRING'),try_variant_get(JSONFIELD, '$["ATINN"]', 'STRING'),try_variant_get(JSONFIELD, '$["ATZHL"]', 'STRING'),try_variant_get(JSONFIELD, '$["MAFID"]', 'STRING'),try_variant_get(JSONFIELD, '$["KLART"]', 'STRING'),try_variant_get(JSONFIELD, '$["ADZHL"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),
	
	transform_data as (
	SELECT 
		`OBJEK`, 
 	 	`ATINN`, 
 	 	`ATZHL`, 
 	 	`MAFID`, 
 	 	`KLART`, 
 	 	`ADZHL`, 
 	 	`ATWRT`, 
 	 	`ATFLV`, 
 	 	`ATAWE`, 
 	 	`ATFLB`, 
 	 	`ATAW1`, 
 	 	`ATCOD`, 
 	 	`ATTLV`, 
 	 	`ATTLB`, 
 	 	`ATPRZ`, 
 	 	`ATINC`, 
 	 	`ATAUT`, 
 	 	`AENNR`, 
 	 	`DATUV`, 
 	 	`LKENZ`, 
 	 	`ATIMB`, 
 	 	`ATZIS`, 
 	 	`ATSRT`, 
 	 	`ATVGLART`, 
 	 	`DATUB`, 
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
		CAST(`OBJEK` AS NVARCHAR) AS `OBJEK`, 
 	 	CAST(`ATINN` AS VARCHAR) AS `ATINN`, 
 	 	CAST(`ATZHL` AS VARCHAR) AS `ATZHL`, 
 	 	CAST(`MAFID` AS NVARCHAR) AS `MAFID`, 
 	 	CAST(`KLART` AS NVARCHAR) AS `KLART`, 
 	 	CAST(`ADZHL` AS VARCHAR) AS `ADZHL`, 
 	 	CAST(`ATWRT` AS NVARCHAR) AS `ATWRT`, 
 	 	CAST(`ATFLV` AS DOUBLE) AS `ATFLV`, 
 	 	CAST(`ATAWE` AS NVARCHAR) AS `ATAWE`, 
 	 	CAST(`ATFLB` AS DOUBLE) AS `ATFLB`, 
 	 	CAST(`ATAW1` AS NVARCHAR) AS `ATAW1`, 
 	 	CAST(`ATCOD` AS NVARCHAR) AS `ATCOD`, 
 	 	CAST(`ATTLV` AS DOUBLE) AS `ATTLV`, 
 	 	CAST(`ATTLB` AS DOUBLE) AS `ATTLB`, 
 	 	CAST(`ATPRZ` AS NVARCHAR) AS `ATPRZ`, 
 	 	CAST(`ATINC` AS DOUBLE) AS `ATINC`, 
 	 	CAST(`ATAUT` AS NVARCHAR) AS `ATAUT`, 
 	 	CAST(`AENNR` AS NVARCHAR) AS `AENNR`, 
 	 	CAST(`DATUV` AS TIMESTAMP) AS `DATUV`, 
 	 	CAST(`LKENZ` AS NVARCHAR) AS `LKENZ`, 
 	 	CAST(`ATIMB` AS VARCHAR) AS `ATIMB`, 
 	 	CAST(`ATZIS` AS VARCHAR) AS `ATZIS`, 
 	 	CAST(`ATSRT` AS VARCHAR) AS `ATSRT`, 
 	 	CAST(`ATVGLART` AS NVARCHAR) AS `ATVGLART`, 
 	 	CAST(`DATUB` AS TIMESTAMP) AS `DATUB`, 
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