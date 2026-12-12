/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
    	  alias='SAPAPI_ZCDV_T_CMTU080_T001L',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT DISTINCT
        _FILENAME,
        _FILEDATE, 
     	try_variant_get(JSONFIELD, '$["MANDT"]', 'STRING') AS `MANDT`,
		try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`,
		try_variant_get(JSONFIELD, '$["LGORT"]', 'STRING') AS `LGORT`,
		try_variant_get(JSONFIELD, '$["LGOBE"]', 'STRING') AS `LGOBE`,
		try_variant_get(JSONFIELD, '$["SPART"]', 'STRING') AS `SPART`,
		try_variant_get(JSONFIELD, '$["XLONG"]', 'STRING') AS `XLONG`,
		try_variant_get(JSONFIELD, '$["XBUFX"]', 'STRING') AS `XBUFX`,
		try_variant_get(JSONFIELD, '$["DISKZ"]', 'STRING') AS `DISKZ`,
		try_variant_get(JSONFIELD, '$["XBLGO"]', 'STRING') AS `XBLGO`,
		try_variant_get(JSONFIELD, '$["XRESS"]', 'STRING') AS `XRESS`,
		try_variant_get(JSONFIELD, '$["XHUPF"]', 'STRING') AS `XHUPF`,
		try_variant_get(JSONFIELD, '$["PARLG"]', 'STRING') AS `PARLG`,
		try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING') AS `VKORG`,
		try_variant_get(JSONFIELD, '$["VTWEG"]', 'STRING') AS `VTWEG`,
		try_variant_get(JSONFIELD, '$["VSTEL"]', 'STRING') AS `VSTEL`,
		try_variant_get(JSONFIELD, '$["LIFNR"]', 'STRING') AS `LIFNR`,
		try_variant_get(JSONFIELD, '$["KUNNR"]', 'STRING') AS `KUNNR`,
		try_variant_get(JSONFIELD, '$["MESBS"]', 'STRING') AS `MESBS`,
		try_variant_get(JSONFIELD, '$["MESST"]', 'STRING') AS `MESST`,
		try_variant_get(JSONFIELD, '$["OIHLICNO"]', 'STRING') AS `OIHLICNO`,
		try_variant_get(JSONFIELD, '$["OIGITRFL"]', 'STRING') AS `OIGITRFL`,
		try_variant_get(JSONFIELD, '$["OIBTNKASSIGN"]', 'STRING') AS `OIBTNKASSIGN`
   	FROM {{ source('SAPH','SAP_MMM_EV_T001L') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_MMM_EV_T001L'
        )	
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY LGORT, WERKS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
    SELECT
       
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		WERKS as WERKS,
		LGORT as LGORT,
		LGOBE as LGOBE,
		SPART as SPART,
		XLONG as XLONG,
		XBUFX as XBUFX,
		DISKZ as DISKZ,
		XBLGO as XBLGO,
		XRESS as XRESS,
		XHUPF as XHUPF,
		PARLG as PARLG,
		VKORG as VKORG,
		VTWEG as VTWEG,
		VSTEL as VSTEL,
		LIFNR as LIFNR,
		KUNNR as KUNNR,
		MESBS as MESBS,
		MESST as MESST,
		OIHLICNO as OIHLICNO,
		OIGITRFL as OIGITRFL,
		OIBTNKASSIGN as OIBTNKASSIGN
    FROM source_data 
),
type_data as (
    SELECT
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
		WERKS,
		LGORT,
		LGOBE,
		SPART,
		XLONG,
		XBUFX,
		DISKZ,
		XBLGO,
		XRESS,
		XHUPF,
		PARLG,
		VKORG,
		VTWEG,
		VSTEL,
		LIFNR,
		KUNNR,
		MESBS,
		MESST,
		OIHLICNO,
		OIGITRFL,
		OIBTNKASSIGN
    FROM transform_data 
)

	select * from type_data