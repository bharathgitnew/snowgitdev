/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='merge',
    	  alias='SAPAPI_ZCDV_T_CMTU210_CDHDR',
    	  unique_key = ['OBJECTCLAS',
    'OBJECTID',
    'CHANGENR',
    'TABNAME',
    'TABKEY',
    'FNAME',
    'CHNGIND'],
    	  tags=["finance"],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["Objectclas"]', 'STRING') AS OBJECTCLAS,
		try_variant_get(JSONFIELD, '$["Objectid"]', 'STRING') AS OBJECTID,
		try_variant_get(JSONFIELD, '$["Changenr"]', 'STRING') AS CHANGENR,
		try_variant_get(JSONFIELD, '$["Tabname"]', 'STRING') AS TABNAME,
		try_variant_get(JSONFIELD, '$["Tabkey"]', 'STRING') AS TABKEY,
		try_variant_get(JSONFIELD, '$["Fname"]', 'STRING') AS FNAME,
		try_variant_get(JSONFIELD, '$["Chngind"]', 'STRING') AS CHNGIND,
		try_variant_get(JSONFIELD, '$["Username"]', 'STRING') AS USERNAME,
		try_variant_get(JSONFIELD, '$["Udate"]', 'STRING') AS UDATE,
		try_variant_get(JSONFIELD, '$["Utime"]', 'STRING') AS UTIME,
		try_variant_get(JSONFIELD, '$["Tcode"]', 'STRING') AS TCODE,
		try_variant_get(JSONFIELD, '$["Planchngnr"]', 'STRING') AS PLANCHNGNR,
		try_variant_get(JSONFIELD, '$["ActChngno"]', 'STRING') AS ACTCHNGNO,
		try_variant_get(JSONFIELD, '$["WasPlannd"]', 'STRING') AS WASPLANND,
		try_variant_get(JSONFIELD, '$["Langu"]', 'STRING') AS LANGU,
		try_variant_get(JSONFIELD, '$["Version"]', 'STRING') AS VERSION
    FROM {{ source('SAPAPI','ZCDV_T_CMTU210_CDHDR') }}
	{% if is_tel_incremental() %}WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY OBJECTCLAS,OBJECTID,CHANGENR,TABNAME,TABKEY,FNAME,CHNGIND  ORDER BY _FILENAME DESC, _FILEDATE DESC )) = 1

	),
	
	transform_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        OBJECTCLAS as OBJECTCLAS,
        OBJECTID as OBJECTID,
        CHANGENR as CHANGENR,
        TABNAME as TABNAME,
        TABKEY as TABKEY,
        FNAME as FNAME,
        CHNGIND as CHNGIND,
        USERNAME as USERNAME,
        UDATE as UDATE,
        UTIME as UTIME,
        TCODE as TCODE,
        PLANCHNGNR as PLANCHNGNR,
        ACTCHNGNO as ACT_CHNGNO,
        WASPLANND as WAS_PLANND,
        LANGU as LANGU,
        VERSION as VERSION
FROM source_data 
),

type_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        OBJECTCLAS,
        OBJECTID,
        CHANGENR,
        TABNAME,
        TABKEY,
        FNAME,
        CHNGIND,
        USERNAME,
        UDATE,
        UTIME,
        TCODE,
        PLANCHNGNR,
        ACT_CHNGNO,
        WAS_PLANND,
        LANGU,
        VERSION
FROM transform_data 
)

	select * from type_data