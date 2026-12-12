/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='merge',
    	  alias='SAPAPI_ZCDV_T_CMTU182_ZMAT0013',
    	  unique_key = ['PARTNER',
    'ZDUTY',
    'ZAJC'],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["Partner"]', 'STRING') AS PARTNER,
		try_variant_get(JSONFIELD, '$["Zduty"]', 'STRING') AS ZDUTY,
		try_variant_get(JSONFIELD, '$["Zajc"]', 'STRING') AS ZAJC,
		try_variant_get(JSONFIELD, '$["Seqno"]', 'STRING') AS SEQNO,
		try_variant_get(JSONFIELD, '$["PrcSts"]', 'STRING') AS PRCSTS,
		try_variant_get(JSONFIELD, '$["Zcomc"]', 'STRING') AS ZCOMC,
		try_variant_get(JSONFIELD, '$["Zcostc"]', 'STRING') AS ZCOSTC,
		try_variant_get(JSONFIELD, '$["Zgpc"]', 'STRING') AS ZGPC,
		try_variant_get(JSONFIELD, '$["Country"]', 'STRING') AS COUNTRY,
		try_variant_get(JSONFIELD, '$["Zjobfg"]', 'STRING') AS ZJOBFG,
		try_variant_get(JSONFIELD, '$["Zjobf"]', 'STRING') AS ZJOBF,
		try_variant_get(JSONFIELD, '$["Zposition"]', 'STRING') AS ZPOSITION,
		try_variant_get(JSONFIELD, '$["DelFlg"]', 'STRING') AS DELFLG,
		try_variant_get(JSONFIELD, '$["CDate"]', 'STRING') AS CDATE,
		try_variant_get(JSONFIELD, '$["CTime"]', 'STRING') AS CTIME,
		try_variant_get(JSONFIELD, '$["CUser"]', 'STRING') AS CUSER,
		try_variant_get(JSONFIELD, '$["CPgm"]', 'STRING') AS CPGM,
		try_variant_get(JSONFIELD, '$["UDate"]', 'STRING') AS UDATE,
		try_variant_get(JSONFIELD, '$["UTime"]', 'STRING') AS UTIME,
		try_variant_get(JSONFIELD, '$["UUser"]', 'STRING') AS UUSER,
		try_variant_get(JSONFIELD, '$["UPgm"]', 'STRING') AS UPGM
    FROM {{ source('SAPAPI','ZCDV_T_CMTU182_ZMAT0013') }}
	{% if is_tel_incremental() %}WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY PARTNER,ZDUTY,ZAJC  ORDER BY _FILENAME DESC, _FILEDATE DESC )) = 1

	),
	
	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		PARTNER as PARTNER,
		ZDUTY as ZDUTY,
		ZAJC as ZAJC,
		SEQNO as SEQNO,
		PRCSTS as PRCSTS,
		ZCOMC as ZCOMC,
		ZCOSTC as ZCOSTC,
		ZGPC as ZGPC,
		COUNTRY as COUNTRY,
		ZJOBFG as ZJOBFG,
		ZJOBF as ZJOBF,
		ZPOSITION as ZPOSITION,
		DELFLG as DELFLG,
		CDATE as CDATE,
		CTIME as CTIME,
		CUSER as CUSER,
		CPGM as CPGM,
		UTIME as UTIME,
		UUSER as UUSER,
		UPGM as UPGM,
		UDATE as UDATE
    FROM source_data 
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        AUDIT_LOG_ID,
        _ROW_HASH,
		PARTNER,
		ZDUTY,
		ZAJC,
		SEQNO,
		PRCSTS,
		ZCOMC,
		ZCOSTC,
		ZGPC,
		COUNTRY,
		ZJOBFG,
		ZJOBF,
		ZPOSITION,
		DELFLG,
		CDATE,
		CTIME,
		CUSER,
		CPGM,
		UTIME,
		UUSER,
		UPGM,
		UDATE
    FROM transform_data 
)

	select * from type_data