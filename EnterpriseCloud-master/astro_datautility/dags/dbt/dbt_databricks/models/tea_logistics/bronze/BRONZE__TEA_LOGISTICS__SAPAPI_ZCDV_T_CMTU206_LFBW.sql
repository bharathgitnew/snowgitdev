/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPAPI_ZCDV_T_CMTU206_LFBW',
    	  tags=["finance", "insert_overwrite_tea_logistics"],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["LIFNR"]', 'STRING') AS `LIFNR`,
 	 	try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`,
 	 	try_variant_get(JSONFIELD, '$["WITHT"]', 'STRING') AS `WITHT`,
		try_variant_get(JSONFIELD, '$["WT_SUBJCT"]', 'STRING') AS `WTSUBJCT`,
 	 	try_variant_get(JSONFIELD, '$["QSREC"]', 'STRING') AS `QSREC`,
 	 	try_variant_get(JSONFIELD, '$["WT_WTSTCD"]', 'STRING') AS `WTWTSTCD`,
 	 	try_variant_get(JSONFIELD, '$["WT_WITHCD"]', 'STRING') AS `WTWITHCD`,
 	 	try_variant_get(JSONFIELD, '$["WT_EXNR"]', 'STRING') AS `WTEXNR`,
 	 	try_variant_get(JSONFIELD, '$["WT_EXRT"]', 'STRING') AS `WTEXRT`,
 	 	try_variant_get(JSONFIELD, '$["WT_EXDF"]', 'STRING') AS `WTEXDF`,
 	 	try_variant_get(JSONFIELD, '$["WT_EXDT"]', 'STRING') AS `WTEXDT`,
 	 	try_variant_get(JSONFIELD, '$["WT_WTEXRS"]', 'STRING') AS `WTWTEXRS`
    FROM {{ source('SAPH','SAP_FIM_EV_LFBW_GMX') }}
    WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_FIM_EV_LFBW_GMX'
        )
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY BUKRS, LIFNR, WITHT ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        MANDT as MANDT,
        LIFNR as LIFNR,
        BUKRS as BUKRS,
        WITHT as WITHT,
        Case when `WTSUBJCT`='X' then 'true' else 'false' end as WTSUBJCT,
        coalesce(QSREC,'', 0) as QSREC,
        coalesce(WTWTSTCD,'', 0) as WTWTSTCD,
        LPAD(coalesce(WTWITHCD,'', 0),2,'0') as WTWITHCD,
        coalesce(WTEXNR,'', 0) as WTEXNR,
        WTEXRT as WTEXRT,
        LPAD(coalesce(WTEXDF,'', 0),8,'0') as WTEXDF,
        LPAD(coalesce(WTEXDT,'', 0),8,'0') as WTEXDT,
        coalesce(WTWTEXRS,'', 0) as WTWTEXRS
FROM source_data 
),

type_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        MANDT,
        LIFNR,
        BUKRS,
        WITHT,
        WTSUBJCT,
        QSREC,
        WTWTSTCD,
        WTWITHCD,
        WTEXNR,
        CAST(WTEXRT as number(38,2)) as WTEXRT,
        WTEXDF,
        WTEXDT,
        WTWTEXRS
FROM transform_data 
)

	select * from type_data