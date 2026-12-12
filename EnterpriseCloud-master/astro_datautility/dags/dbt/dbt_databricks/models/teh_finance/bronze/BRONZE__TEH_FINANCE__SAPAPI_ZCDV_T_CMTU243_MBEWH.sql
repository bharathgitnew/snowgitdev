/************
    Model file generated from SAPAPIUtility
    *************/


    {{ config(
          materialized='tel_incremental',
          incremental_strategy='merge',
          alias='SAPAPI_ZCDV_T_CMTU243_MBEWH',
          unique_key=['MATNR','BWKEY','LFGJA','LFMON','BWTAR'],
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
		from {{ source('SAPAPI','ZCDV_T_CMTU243_MBEWH') }}
	 {% if is_tel_incremental() %}WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["BWKEY"]', 'STRING'),try_variant_get(JSONFIELD, '$["LFGJA"]', 'STRING'),try_variant_get(JSONFIELD, '$["LFMON"]', 'STRING'),try_variant_get(JSONFIELD, '$["BWTAR"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),
    transform_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
        _UPLOADDATE,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        `MATNR`,
 	 	`BWKEY`,
 	 	COALESCE(`BWTAR`,'') AS `BWTAR`, --Changes as a part of GMX migration
 	 	`LFGJA`,
 	 	CASE WHEN LENGTH(`LFMON`)=1 THEN CONCAT('0',`LFMON`) ELSE `LFMON` END AS `LFMON`,--Changes as a part of GMX migration
 	 	`LBKUM`,
 	 	`SALK3`,
		coalesce(`VPRSV`,'', 0) as `VPRSV`,
 	 	`VERPR`,
 	 	`STPRS`,
 	 	`PEINH`,
		coalesce(`BKLAS`,'', 0) as `BKLAS`,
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

