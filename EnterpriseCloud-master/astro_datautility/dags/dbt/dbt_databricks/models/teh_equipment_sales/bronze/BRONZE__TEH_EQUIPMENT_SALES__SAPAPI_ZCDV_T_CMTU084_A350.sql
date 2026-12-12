/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='merge',
    	  alias='SAPAPI_ZCDV_T_CMTU084_A350',
    	  unique_key = ['KAPPL',
    'KSCHL',
    'VKORG',
    'KFRST',
    'DATAB'],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["Kappl"]', 'STRING') AS KAPPL,
		try_variant_get(JSONFIELD, '$["Kschl"]', 'STRING') AS KSCHL,
		try_variant_get(JSONFIELD, '$["Vkorg"]', 'STRING') AS VKORG,
		try_variant_get(JSONFIELD, '$["Kfrst"]', 'STRING') AS KFRST,
		try_variant_get(JSONFIELD, '$["Datbi"]', 'STRING') AS DATBI,
		try_variant_get(JSONFIELD, '$["Datab"]', 'STRING') AS DATAB,
		try_variant_get(JSONFIELD, '$["Kbstat"]', 'STRING') AS KBSTAT,
		try_variant_get(JSONFIELD, '$["Knumh"]', 'STRING') AS KNUMH,
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE
    FROM {{ source('SAPAPI','ZCDV_T_CMTU084_A350') }}
	{% if is_tel_incremental() %}WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY KAPPL,KSCHL,VKORG,KFRST,DATAB ORDER BY _FILENAME DESC, _FILEDATE DESC, KNUMH DESC)) = 1

	),
	
	transform_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        KAPPL as KAPPL,
        KSCHL as KSCHL,
        VKORG as VKORG,
        KFRST as KFRST,
        lead(DATAB) over (partition by KAPPL,KSCHL,VKORG,KFRST order by DATAB) as NEXT_DATAB,
        date_format(dateadd('day', -1, try_to_date(NEXT_DATAB, 'yyyyMMdd')), 'yyyyMMdd') as ADJ_DATBI,
        coalesce(ADJ_DATBI, DATBI, 0) as DATBI,
        DATAB as DATAB,
        KBSTAT as KBSTAT,
        KNUMH as KNUMH,
        UPDATE_DATE as UPDATE_DATE
FROM source_data 
),

type_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        KAPPL,
        KSCHL,
        VKORG,
        KFRST,
        DATBI,
        DATAB,
        KBSTAT,
        KNUMH,
        UPDATE_DATE
FROM transform_data 
)

	select * from type_data