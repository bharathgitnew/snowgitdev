/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='merge',
    	  alias='SAPAPI_ZCDV_T_CMTU121_SKAT',
    	  unique_key = ['SPRAS',
    'KTOPL',
    'SAKNR'],
    	  transient=false	
) }} 

	
with source_data as ( 
    SELECT
        _FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["gl_acct"]', 'STRING') AS SAKNR,
		try_variant_get(JSONFIELD, '$["chrt_accts"]', 'STRING') AS KTOPL,
		try_variant_get(JSONFIELD, '$["gl_acct_type"]', 'STRING') AS GLACCOUNT_TYPE,
		try_variant_get(JSONFIELD, '$["acct_group"]', 'STRING') AS KTOKS,
		try_variant_get(JSONFIELD, '$["short_text"]', 'STRING') AS TXT20,
		try_variant_get(JSONFIELD, '$["long_text"]', 'STRING') AS TXT50,
		try_variant_get(JSONFIELD, '$["group_acct"]', 'STRING') AS BILKT,
		try_variant_get(JSONFIELD, '$["language"]', 'STRING') AS SPRAS,
		try_variant_get(JSONFIELD, '$["create_date"]', 'STRING') AS ERDAT,
		try_variant_get(JSONFIELD, '$["created_by"]', 'STRING') AS ERNAM,
		try_variant_get(JSONFIELD, '$["group_chrt_accts"]', 'STRING') AS KKTPL,
		try_variant_get(JSONFIELD, '$["creation_date"]', 'STRING') AS CDATE,
		try_variant_get(JSONFIELD, '$["creation_time"]', 'STRING') AS CTIME,
		try_variant_get(JSONFIELD, '$["creation_datetime"]', 'STRING') AS CDATM,
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE,
		try_variant_get(JSONFIELD, '$["update_time"]', 'STRING') AS UTIME,
		try_variant_get(JSONFIELD, '$["update_datetime"]', 'STRING') AS UDATM,
		try_variant_get(JSONFIELD, '$["deletion_flag"]', 'STRING') AS XLOEV
    FROM 
     {{ source('SAPAPI','ZCDV_CM0280_10_SKAT') }}
	{% if is_tel_incremental() %}WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY SPRAS,KTOPL,SAKNR  ORDER BY _FILENAME DESC, _FILEDATE DESC )) = 1

	),
	
	
transform_data as ( 
    SELECT
        _FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) AS _ROW_HASH,
		SPRAS AS SPRAS,
		KTOPL as KTOPL,
		SAKNR as SAKNR,
		TXT20 as TXT20,
		TXT50 as TXT50,
		NULL AS MCOD1,
		NULL AS LASTCHANGEDTS,
		UPDATE_DATE AS UPDATE_DATE
    FROM 
     source_data 
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		SPRAS,
		KTOPL,
		SAKNR,
		TXT20,
		TXT50,
		MCOD1,
		LASTCHANGEDTS,
		UPDATE_DATE
    FROM transform_data 
)

	select * from type_data