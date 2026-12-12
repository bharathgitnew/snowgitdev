/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
    	  alias='SAPAPI_ZCDV_T_CMTU231_ZSDT0176',
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILENAME,
        _FILEDATE,
		try_variant_get(JSONFIELD, '$["MANDT"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["SEQNO"]', 'STRING') AS SEQNO,
		try_variant_get(JSONFIELD, '$["PRC_STS"]', 'STRING') AS PRC_STS,
		try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING') AS VKORG,
		try_variant_get(JSONFIELD, '$["ZMESID"]', 'STRING') AS ZMESID,
		try_variant_get(JSONFIELD, '$["ZMLNO"]', 'STRING') AS ZMLNO,
		try_variant_get(JSONFIELD, '$["ZMESD"]', 'STRING') AS ZMESD,
		try_variant_get(JSONFIELD, '$["ZDATAT"]', 'STRING') AS ZDATAT,
		try_variant_get(JSONFIELD, '$["ZDOCI"]', 'STRING') AS ZDOCI,
		try_variant_get(JSONFIELD, '$["ZTRID"]', 'STRING') AS ZTRID,
		try_variant_get(JSONFIELD, '$["ZTLNO"]', 'STRING') AS ZTLNO,
		try_variant_get(JSONFIELD, '$["ZCUSR1"]', 'STRING') AS ZCUSR1,
		try_variant_get(JSONFIELD, '$["ZCUSR2"]', 'STRING') AS ZCUSR2,
		try_variant_get(JSONFIELD, '$["ZCUSSP"]', 'STRING') AS ZCUSSP,
		try_variant_get(JSONFIELD, '$["ZCURR"]', 'STRING') AS ZCURR,
		try_variant_get(JSONFIELD, '$["ZCUSCO"]', 'STRING') AS ZCUSCO,
		try_variant_get(JSONFIELD, '$["ZCUSST"]', 'STRING') AS ZCUSST,
		try_variant_get(JSONFIELD, '$["ZCUSFA"]', 'STRING') AS ZCUSFA,
		try_variant_get(JSONFIELD, '$["ZMATNR"]', 'STRING') AS ZMATNR,
		try_variant_get(JSONFIELD, '$["ZCUSITC"]', 'STRING') AS ZCUSITC,
		try_variant_get(JSONFIELD, '$["ZCUSITD"]', 'STRING') AS ZCUSITD,
		try_variant_get(JSONFIELD, '$["ZGMTCD"]', 'STRING') AS ZGMTCD,
		try_variant_get(JSONFIELD, '$["ZQTYZ"]', 'STRING') AS ZQTYZ,
		try_variant_get(JSONFIELD, '$["ZVRKME"]', 'STRING') AS ZVRKME,
		try_variant_get(JSONFIELD, '$["ZCUSTRT"]', 'STRING') AS ZCUSTRT,
		try_variant_get(JSONFIELD, '$["ZCUSTRR"]', 'STRING') AS ZCUSTRR,
		try_variant_get(JSONFIELD, '$["ZCONT"]', 'STRING') AS ZCONT,
		try_variant_get(JSONFIELD, '$["ZSERNR"]', 'STRING') AS ZSERNR,
		try_variant_get(JSONFIELD, '$["ZCUSSER"]', 'STRING') AS ZCUSSER,
		try_variant_get(JSONFIELD, '$["DEL_FLG"]', 'STRING') AS DEL_FLG,
		try_variant_get(JSONFIELD, '$["C_DATE"]', 'STRING') AS C_DATE,
		try_variant_get(JSONFIELD, '$["C_TIME"]', 'STRING') AS C_TIME,
		try_variant_get(JSONFIELD, '$["C_USER"]', 'STRING') AS C_USER,
		try_variant_get(JSONFIELD, '$["C_PGM"]', 'STRING') AS C_PGM,
		try_variant_get(JSONFIELD, '$["U_DATE"]', 'STRING') AS U_DATE,
		try_variant_get(JSONFIELD, '$["U_TIME"]', 'STRING') AS U_TIME,
		try_variant_get(JSONFIELD, '$["U_USER"]', 'STRING') AS U_USER,
		try_variant_get(JSONFIELD, '$["U_PGM"]', 'STRING') AS U_PGM
    from {{ source('SAPH','SAP_SDT_EV_ZSDT0176_GMX') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_SDT_EV_ZSDT0176_GMX'
        )
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["SEQNO"]', 'STRING') ORDER BY _FILEDATE DESC, _UPLOADDATE DESC )) = 1
	),

	transform_data as (
    SELECT
        _FILENAME AS _FILENAME,
        _FILEDATE AS _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		LPAD(coalesce(`SEQNO`,'', 0),10,'0') as `SEQNO`,
		MANDT as MANDT,
		coalesce(`PRC_STS`,'', 0) as `PRC_STS`,
 	 	`VKORG`,
		coalesce(`ZMESID`,'', 0) as `ZMESID`,
		coalesce(`ZMLNO`,'', 0) as `ZMLNO`,
		coalesce(`ZMESD`,'', 0) as `ZMESD`,
 	 	`ZDATAT`,
		coalesce(`ZDOCI`,'', 0) as `ZDOCI`,
		coalesce(`ZTRID`,'', 0) as `ZTRID`,
		coalesce(`ZTLNO`,'', 0) as `ZTLNO`,
		coalesce(`ZCUSR1`,'', 0) as `ZCUSR1`,
		coalesce(`ZCUSR2`,'', 0) as `ZCUSR2`,
		coalesce(`ZCUSSP`,'', 0) as `ZCUSSP`,
		coalesce(`ZCURR`,'', 0) as `ZCURR`,
 	 	`ZCUSCO`,
		coalesce(`ZCUSST`,'', 0) as `ZCUSST`,
		coalesce(`ZCUSFA`,'', 0) as `ZCUSFA`,
		coalesce(`ZMATNR`,'', 0) as `ZMATNR`,
		coalesce(`ZCUSITC`,'', 0) as `ZCUSITC`,
		coalesce(`ZCUSITD`,'', 0) as `ZCUSITD`,
		coalesce(`ZGMTCD`,'', 0) as `ZGMTCD`,
		coalesce(`ZQTYZ`,'', 0) as `ZQTYZ`,
 	 	`ZVRKME`,
 	 	coalesce(`ZCUSTRT`,'', 0) as `ZCUSTRT`,
		coalesce(`ZCUSTRR`,'', 0) as `ZCUSTRR`,
		coalesce(`ZCONT`,'', 0) as `ZCONT`,
		coalesce(`ZSERNR`,'', 0) as `ZSERNR`,
		coalesce(`ZCUSSER`,'', 0) as `ZCUSSER`,
		Case when `DEL_FLG`='X' then 'true' else 'false' end as `DEL_FLG`,
		C_USER as C_USER,
		coalesce(C_PGM,'', 0) as C_PGM,
		U_USER as U_USER,
		U_PGM as U_PGM,
		COALESCE(REGEXP_REPLACE(try_to_date(`U_DATE`),'-',''),'') as U_DATE,
		concat(split_part(TRY_TO_TIME(U_TIME),':',1),
		split_part(TRY_TO_TIME(U_TIME),':',2),
		split_part(TRY_TO_TIME(U_TIME),':',3)
		) AS U_TIME
    FROM source_data 
),

type_data as (
    SELECT
        _FILENAME,
        _FILEDATE,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		SEQNO,
		MANDT,
		PRC_STS,
		VKORG,
		ZMESID,
		ZMLNO,
		ZMESD,
		ZDATAT,
		ZDOCI,
		ZTRID,
		ZTLNO,
		ZCUSR1,
		ZCUSR2,
		ZCUSSP::number(38,2) as ZCUSSP,
		ZCURR,
		ZCUSCO,
		ZCUSST,
		ZCUSFA,
		ZMATNR,
		ZCUSITC,
		ZCUSITD,
		ZGMTCD,
		ZQTYZ,
		ZVRKME,
		ZCUSTRT,
		ZCUSTRR,
		ZCONT,
		ZSERNR,
		ZCUSSER,
		DEL_FLG,
		C_USER,
		C_PGM,
		U_USER,
		U_PGM,
		U_DATE,
		U_TIME
    FROM transform_data 
)
	select * from type_data