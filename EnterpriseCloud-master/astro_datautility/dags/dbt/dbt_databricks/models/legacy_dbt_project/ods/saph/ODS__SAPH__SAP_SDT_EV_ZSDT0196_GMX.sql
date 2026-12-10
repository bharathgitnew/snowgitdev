/************
	Model file generated from gmxDbtTemplateUtility.ipynb 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='SAP_SDT_EV_ZSDT0196_GMX',
    	  unique_key = ['SEQNO'],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		try_variant_get(JSONFIELD, '$["SEQNO"]', 'STRING') AS `SEQNO`, 
 	 	try_variant_get(JSONFIELD, '$["PRC_STS"]', 'STRING') AS `PRC_STS`, 
 	 	try_variant_get(JSONFIELD, '$["ZZVKORG"]', 'STRING') AS `ZZVKORG`, 
 	 	try_variant_get(JSONFIELD, '$["ZZVBELN_C"]', 'STRING') AS `ZZVBELN_C`, 
 	 	try_variant_get(JSONFIELD, '$["ZZPOSNR_C"]', 'STRING') AS `ZZPOSNR_C`, 
 	 	try_variant_get(JSONFIELD, '$["ZZIHREZ_C"]', 'STRING') AS `ZZIHREZ_C`, 
 	 	try_variant_get(JSONFIELD, '$["ZZCNZZ_C"]', 'STRING') AS `ZZCNZZ_C`, 
 	 	try_variant_get(JSONFIELD, '$["ZZVBELN_M"]', 'STRING') AS `ZZVBELN_M`, 
 	 	try_variant_get(JSONFIELD, '$["ZZAUART_M"]', 'STRING') AS `ZZAUART_M`, 
 	 	try_variant_get(JSONFIELD, '$["ZZPOSNR_M"]', 'STRING') AS `ZZPOSNR_M`, 
 	 	try_variant_get(JSONFIELD, '$["ZZVBELN_S"]', 'STRING') AS `ZZVBELN_S`, 
 	 	try_variant_get(JSONFIELD, '$["ZZAUART_S"]', 'STRING') AS `ZZAUART_S`, 
 	 	try_variant_get(JSONFIELD, '$["ZZPOSNR_S"]', 'STRING') AS `ZZPOSNR_S`, 
 	 	try_variant_get(JSONFIELD, '$["ZZSLSB_S"]', 'STRING') AS `ZZSLSB_S`, 
 	 	try_variant_get(JSONFIELD, '$["DEL_FLG"]', 'STRING') AS `DEL_FLG`, 
 	 	try_variant_get(JSONFIELD, '$["C_DATE"]', 'STRING') AS `C_DATE`, 
 	 	try_variant_get(JSONFIELD, '$["C_TIME"]', 'STRING') AS `C_TIME`, 
 	 	try_variant_get(JSONFIELD, '$["C_USER"]', 'STRING') AS `C_USER`, 
 	 	try_variant_get(JSONFIELD, '$["C_PGM"]', 'STRING') AS `C_PGM`, 
 	 	try_variant_get(JSONFIELD, '$["U_DATE"]', 'STRING') AS `U_DATE`, 
 	 	try_variant_get(JSONFIELD, '$["U_TIME"]', 'STRING') AS `U_TIME`, 
 	 	try_variant_get(JSONFIELD, '$["U_USER"]', 'STRING') AS `U_USER`, 
 	 	try_variant_get(JSONFIELD, '$["U_PGM"]', 'STRING') AS `U_PGM`, 
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
		_FILEDATE,
		_FILENAME
	from {{ source('SAPH','SAP_SDT_EV_ZSDT0196_GMX') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["SEQNO"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),
	
	transform_data as (
	SELECT 
		`SEQNO`, 
 	 	`PRC_STS`, 
 	 	`ZZVKORG`, 
 	 	`ZZVBELN_C`, 
 	 	`ZZPOSNR_C`, 
 	 	`ZZIHREZ_C`, 
 	 	`ZZCNZZ_C`, 
 	 	`ZZVBELN_M`, 
 	 	`ZZAUART_M`, 
 	 	`ZZPOSNR_M`, 
 	 	`ZZVBELN_S`, 
 	 	`ZZAUART_S`, 
 	 	`ZZPOSNR_S`, 
 	 	`ZZSLSB_S`, 
 	 	`DEL_FLG`, 
 	 	`C_DATE`, 
 	 	`C_TIME`, 
 	 	`C_USER`, 
 	 	`C_PGM`, 
 	 	`U_DATE`, 
 	 	`U_TIME`, 
 	 	`U_USER`, 
 	 	`U_PGM`, 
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
		CAST(`SEQNO` AS VARCHAR) AS `SEQNO`, 
 	 	CAST(`PRC_STS` AS NVARCHAR) AS `PRC_STS`, 
 	 	CAST(`ZZVKORG` AS NVARCHAR) AS `ZZVKORG`, 
 	 	CAST(`ZZVBELN_C` AS NVARCHAR) AS `ZZVBELN_C`, 
 	 	CAST(`ZZPOSNR_C` AS VARCHAR) AS `ZZPOSNR_C`, 
 	 	CAST(`ZZIHREZ_C` AS NVARCHAR) AS `ZZIHREZ_C`, 
 	 	CAST(`ZZCNZZ_C` AS NVARCHAR) AS `ZZCNZZ_C`, 
 	 	CAST(`ZZVBELN_M` AS NVARCHAR) AS `ZZVBELN_M`, 
 	 	CAST(`ZZAUART_M` AS NVARCHAR) AS `ZZAUART_M`, 
 	 	CAST(`ZZPOSNR_M` AS NVARCHAR) AS `ZZPOSNR_M`, 
 	 	CAST(`ZZVBELN_S` AS NVARCHAR) AS `ZZVBELN_S`, 
 	 	CAST(`ZZAUART_S` AS NVARCHAR) AS `ZZAUART_S`, 
 	 	CAST(`ZZPOSNR_S` AS VARCHAR) AS `ZZPOSNR_S`, 
 	 	CAST(`ZZSLSB_S` AS NVARCHAR) AS `ZZSLSB_S`, 
 	 	CAST(`DEL_FLG` AS NVARCHAR) AS `DEL_FLG`, 
 	 	CAST(`C_DATE` AS TIMESTAMP) AS `C_DATE`, 
 	 	CAST(`C_TIME` AS VARCHAR) AS `C_TIME`, 
 	 	CAST(`C_USER` AS NVARCHAR) AS `C_USER`, 
 	 	CAST(`C_PGM` AS NVARCHAR) AS `C_PGM`, 
 	 	CAST(`U_DATE` AS TIMESTAMP) AS `U_DATE`, 
 	 	CAST(`U_TIME` AS VARCHAR) AS `U_TIME`, 
 	 	CAST(`U_USER` AS NVARCHAR) AS `U_USER`, 
 	 	CAST(`U_PGM` AS NVARCHAR) AS `U_PGM`, 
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