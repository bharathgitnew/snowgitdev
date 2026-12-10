/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='SAP_FIM_EV_KNB1',
    	  unique_key = ['KUNNR',
    'BUKRS'],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING') AS `KUNNR`, 
 	 	try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`, 
 	 	try_variant_get(JSONFIELD, '$["PERNR"]', 'STRING') AS `PERNR`, 
 	 	try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS `ERDAT`, 
 	 	try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS `ERNAM`, 
 	 	try_variant_get(JSONFIELD, '$["SPERR"]', 'STRING') AS `SPERR`, 
 	 	try_variant_get(JSONFIELD, '$["LOEVM"]', 'STRING') AS `LOEVM`, 
 	 	try_variant_get(JSONFIELD, '$["ZUAWA"]', 'STRING') AS `ZUAWA`, 
 	 	try_variant_get(JSONFIELD, '$["BUSAB"]', 'STRING') AS `BUSAB`, 
 	 	try_variant_get(JSONFIELD, '$["AKONT"]', 'STRING') AS `AKONT`, 
 	 	try_variant_get(JSONFIELD, '$["BEGRU"]', 'STRING') AS `BEGRU`, 
 	 	try_variant_get(JSONFIELD, '$["KNRZE"]', 'STRING') AS `KNRZE`, 
 	 	try_variant_get(JSONFIELD, '$["KNRZB"]', 'STRING') AS `KNRZB`, 
 	 	try_variant_get(JSONFIELD, '$["ZAHLS"]', 'STRING') AS `ZAHLS`, 
 	 	try_variant_get(JSONFIELD, '$["ZTERM"]', 'STRING') AS `ZTERM`, 
 	 	try_variant_get(JSONFIELD, '$["ZSABE"]', 'STRING') AS `ZSABE`, 
 	 	try_variant_get(JSONFIELD, '$["KVERM"]', 'STRING') AS `KVERM`, 
 	 	try_variant_get(JSONFIELD, '$["HBKID"]', 'STRING') AS `HBKID`, 
 	 	try_variant_get(JSONFIELD, '$["XVERR"]', 'STRING') AS `XVERR`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_FIM_EV_KNB1') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),
	
	transform_data as (
	SELECT 
		`KUNNR`, 
 	 	`BUKRS`, 
 	 	`PERNR`, 
 	 	`ERDAT`, 
 	 	`ERNAM`, 
 	 	`SPERR`, 
 	 	`LOEVM`, 
 	 	`ZUAWA`, 
 	 	`BUSAB`, 
 	 	`AKONT`, 
 	 	`BEGRU`, 
 	 	`KNRZE`, 
 	 	`KNRZB`, 
 	 	`ZAHLS`, 
 	 	`ZTERM`, 
 	 	`ZSABE`, 
 	 	`KVERM`, 
 	 	`HBKID`, 
 	 	`XVERR`, 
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
		CAST(`KUNNR` AS NVARCHAR) AS `KUNNR`, 
 	 	CAST(`BUKRS` AS NVARCHAR) AS `BUKRS`, 
 	 	CAST(`PERNR` AS VARCHAR) AS `PERNR`, 
 	 	CAST(`ERDAT` AS TIMESTAMP) AS `ERDAT`, 
 	 	CAST(`ERNAM` AS NVARCHAR) AS `ERNAM`, 
 	 	CAST(`SPERR` AS NVARCHAR) AS `SPERR`, 
 	 	CAST(`LOEVM` AS NVARCHAR) AS `LOEVM`, 
 	 	CAST(`ZUAWA` AS NVARCHAR) AS `ZUAWA`, 
 	 	CAST(`BUSAB` AS NVARCHAR) AS `BUSAB`, 
 	 	CAST(`AKONT` AS NVARCHAR) AS `AKONT`, 
 	 	CAST(`BEGRU` AS NVARCHAR) AS `BEGRU`, 
 	 	CAST(`KNRZE` AS NVARCHAR) AS `KNRZE`, 
 	 	CAST(`KNRZB` AS NVARCHAR) AS `KNRZB`, 
 	 	CAST(`ZAHLS` AS NVARCHAR) AS `ZAHLS`, 
 	 	CAST(`ZTERM` AS NVARCHAR) AS `ZTERM`, 
 	 	CAST(`ZSABE` AS NVARCHAR) AS `ZSABE`, 
 	 	CAST(`KVERM` AS NVARCHAR) AS `KVERM`, 
 	 	CAST(`HBKID` AS NVARCHAR) AS `HBKID`, 
 	 	CAST(`XVERR` AS NVARCHAR) AS `XVERR`, 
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