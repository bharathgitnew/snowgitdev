/************
    Model file generated from SAPAPIUtility 
    *************/
    
    
    {{ config(
          materialized='incremental',
          incremental_strategy='merge',
          alias='ZCDV_T_CMTU246_EBEWH',
          unique_key = ['MATNR','BWKEY','BWTAR','SOBKZ','VBELN','POSNR','LFGJA','LFMON'],
          transient=false    
) }} 
    
    with source_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
        _UPLOADDATE,
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') as MATNR,
		try_variant_get(JSONFIELD, '$["BWKEY"]', 'STRING') as BWKEY,
		try_variant_get(JSONFIELD, '$["BWTAR"]', 'STRING') as BWTAR,
		try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING') as SOBKZ,
		try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING') as VBELN,
		try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING') as POSNR,
		try_variant_get(JSONFIELD, '$["LFGJA"]', 'STRING') as LFGJA,
		try_variant_get(JSONFIELD, '$["LFMON"]', 'STRING') as LFMON,
		try_variant_get(JSONFIELD, '$["LBKUM"]', 'STRING') as LBKUM,
		try_variant_get(JSONFIELD, '$["SALK3"]', 'STRING') as SALK3,
		try_variant_get(JSONFIELD, '$["VPRSV"]', 'STRING') as VPRSV,
		try_variant_get(JSONFIELD, '$["VERPR"]', 'STRING') as VERPR,
		try_variant_get(JSONFIELD, '$["STPRS"]', 'STRING') as STPRS,
		try_variant_get(JSONFIELD, '$["PEINH"]', 'STRING') as PEINH,
		try_variant_get(JSONFIELD, '$["BKLAS"]', 'STRING') as BKLAS,
		try_variant_get(JSONFIELD, '$["SALKV"]', 'STRING') as SALKV,
		try_variant_get(JSONFIELD, '$["VKSAL"]', 'STRING') as VKSAL 
        FROM {{ source('SAPH', 'SAP_US_MMT_EV_EBEWH') }} AS ZCDV_T_CMTU246_EBEWH
		{% if is_incremental() %}WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["BWKEY"]', 'STRING'),try_variant_get(JSONFIELD, '$["BWTAR"]', 'STRING'),try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING'),try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING'),try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["LFGJA"]', 'STRING'),try_variant_get(JSONFIELD, '$["LFMON"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
    --where _FILEDATE = (select ifnull(try_to_timestamp_ntz(max(MAX_FILE_DATE), 'YYYY-MM-DD_hh_mi_ss_ff6'), '1970-01-01') from {{ source('SAPAPI', 'CONTROLTABLE') }} where TABLE_NAME = 'ZCDV_T_CMTU246')
    ),
    transform_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
        _UPLOADDATE,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
        `MATNR`, 
 	 	`BWKEY`, 
 	 	COALESCE(`BWTAR`,'') AS `BWTAR`,
 	 	`SOBKZ`, 
 	 	`VBELN`, 
 	 	LPAD(`POSNR`,6,'0') AS `POSNR`,
 	 	`LFGJA`, 
 	 	LPAD(`LFMON`,2,'0') AS `LFMON`,
 	 	`LBKUM`, 
 	 	`SALK3`, 
 	 	`VPRSV`, 
 	 	`VERPR`, 
 	 	`STPRS`, 
 	 	`PEINH`, 
 	 	`BKLAS`, 
 	 	`SALKV`, 
 	 	`VKSAL`
        FROM source_data
    ),
    type_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
        _UPLOADDATE,
		AUDIT_LOG_ID,
        _ROW_HASH,
        `MATNR`, 
 	 	`BWKEY`, 
 	 	`BWTAR`, 
 	 	`SOBKZ`, 
 	 	`VBELN`, 
 	 	`POSNR`, 
 	 	`LFGJA`, 
 	 	`LFMON`, 
 	 	`LBKUM`, 
 	 	`SALK3`, 
 	 	`VPRSV`, 
 	 	`VERPR`, 
 	 	`STPRS`, 
 	 	`PEINH`, 
 	 	`BKLAS`, 
 	 	`SALKV`, 
 	 	`VKSAL`
        FROM transform_data
    )
    SELECT * FROM type_data