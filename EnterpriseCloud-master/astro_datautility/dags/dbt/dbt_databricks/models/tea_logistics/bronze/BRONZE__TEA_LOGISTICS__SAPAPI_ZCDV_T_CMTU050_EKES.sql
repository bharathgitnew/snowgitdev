{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
    	  alias='SAPAPI_ZCDV_T_CMTU050_EKES',
    	  unique_key = [''],
    	  transient=false	
		) 
	}} 


	with source_data as ( 
    SELECT
        _FILENAME,
        _FILEDATE,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["EBELN"]', 'STRING') AS EBELN,
		LPAD(coalesce(try_variant_get(JSONFIELD, '$["EBELP"]', 'STRING'),'', 0),5,'0') as `EBELP`,
		LPAD(coalesce(try_variant_get(JSONFIELD, '$["ETENS"]', 'STRING'),'', 0),5,'0') as `ETENS`,
		try_variant_get(JSONFIELD, '$["EBTYP"]', 'STRING') AS EBTYP,
		try_variant_get(JSONFIELD, '$["EINDT"]', 'STRING') AS EINDT,
		try_variant_get(JSONFIELD, '$["LPEIN"]', 'STRING') AS LPEIN,
		try_variant_get(JSONFIELD, '$["UZEIT"]', 'STRING') AS UZEIT,
		try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS ERDAT,
		try_variant_get(JSONFIELD, '$["EZEIT"]', 'STRING') AS EZEIT,
		try_variant_get(JSONFIELD, '$["MENGE"]', 'STRING') AS MENGE,
		try_variant_get(JSONFIELD, '$["DABMG"]', 'STRING') AS DABMG,
		try_variant_get(JSONFIELD, '$["ESTKZ"]', 'STRING') AS ESTKZ,
		try_variant_get(JSONFIELD, '$["LOEKZ"]', 'STRING') AS LOEKZ,
		try_variant_get(JSONFIELD, '$["KZDIS"]', 'STRING') AS KZDIS,
		try_variant_get(JSONFIELD, '$["XBLNR"]', 'STRING') AS XBLNR,
		try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING') AS VBELN,
		try_variant_get(JSONFIELD, '$["VBELP"]', 'STRING') AS VBELP,
		try_variant_get(JSONFIELD, '$["MPROF"]', 'STRING') AS MPROF,
		try_variant_get(JSONFIELD, '$["EMATN"]', 'STRING') AS EMATN,
		try_variant_get(JSONFIELD, '$["MAHNZ"]', 'STRING') AS MAHNZ,
		try_variant_get(JSONFIELD, '$["CHARG"]', 'STRING') AS CHARG,
		try_variant_get(JSONFIELD, '$["UECHA"]', 'STRING') AS UECHA,
		try_variant_get(JSONFIELD, '$["REF_ETENS"]', 'STRING') AS REF_ETENS,
		try_variant_get(JSONFIELD, '$["IMWRK"]', 'STRING') AS IMWRK,
		try_variant_get(JSONFIELD, '$["VBELN_ST"]', 'STRING') AS VBELN_ST,
		try_variant_get(JSONFIELD, '$["VBELP_ST"]', 'STRING') AS VBELP_ST,
		try_variant_get(JSONFIELD, '$["HANDOVERDATE"]', 'STRING') AS HANDOVERDATE,
		try_variant_get(JSONFIELD, '$["HANDOVERTIME"]', 'STRING') AS HANDOVERTIME,
		try_variant_get(JSONFIELD, '$["Sgt_Scat"]', 'STRING') AS SGT_SCAT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Msgtstmp"]', 'STRING') AS MSGTSTMP, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Menge"]', 'STRING') AS CWM_MENGE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Dabmg"]', 'STRING') AS CWM_DABMG, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["_Dataaging"]', 'STRING') AS _DATAAGING, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Fsh_Salloc_Qty"]', 'STRING') AS FSH_SALLOC_QTY, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Ormng"]', 'STRING') AS ORMNG, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Tms_Ref_Uuid"]', 'STRING') AS TMS_REF_UUID, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE -- No Mapping in GMX
 	from {{ source('SAPH','SAP_US_MMT_EV_EKES') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_US_MMT_EV_EKES'
        )
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY EBELN, EBELP, ETENS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
    SELECT
        _FILENAME AS _FILENAME,
        _FILEDATE AS _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		EBELN as EBELN,
		LPAD(coalesce(`EBELP`,'', 0),5,'0') as `EBELP`,
		LPAD(coalesce(`ETENS`,'', 0),5,'0') as `ETENS`,
		EBTYP as EBTYP,
		COALESCE(REGEXP_REPLACE(try_to_date(`EINDT`),'-',''),'') as `EINDT`,
		LPEIN as LPEIN,
		REGEXP_REPLACE(`UZEIT`,':') as `UZEIT`,
		COALESCE(REGEXP_REPLACE(try_to_date(`ERDAT`),'-',''),'00000000') as `ERDAT`,
		REGEXP_REPLACE(`EZEIT`,':') as `EZEIT`,
		MENGE as MENGE,
		DABMG as DABMG,
		coalesce(`ESTKZ`,'', 0) as `ESTKZ`,
		coalesce(`LOEKZ`,'', 0) as `LOEKZ`,
		Case when `KZDIS`='X' then 'true' else 'false' end as `KZDIS`,
		coalesce(`XBLNR`,'', 0) as `XBLNR`,
		coalesce(`VBELN`,'', 0) as `VBELN`,
		LPAD(coalesce(`VBELP`,'', 0),6,'0') as `VBELP`,
		coalesce(`MPROF`,'', 0) as `MPROF`,
		coalesce(`EMATN`,'', 0) as `EMATN`,
		MAHNZ as MAHNZ,
		coalesce(`CHARG`,'', 0) as `CHARG`,
		LPAD(coalesce(`UECHA`,'', 0),6,'0') as `UECHA`,
		LPAD(coalesce(`REF_ETENS`,'', 0),5,'0') as `REF_ETENS`,
		Case when `IMWRK`='X' then 'true' else 'false' end as `IMWRK`,
		coalesce(`VBELN_ST`,'', 0) as `VBELN_ST`,
		LPAD(coalesce(`VBELP_ST`,'', 0),6,'0') as `VBELP_ST`,
		HANDOVERDATE as HANDOVERDATE,
		REGEXP_REPLACE(`HANDOVERTIME`,':') as `HANDOVERTIME`,
		SGT_SCAT as SGT_SCAT,
		MSGTSTMP as MSGTSTMP,
		CWM_MENGE as CWM_MENGE,
		CWM_DABMG as CWM_DABMG,
		_DATAAGING as _DATAAGING,
		FSH_SALLOC_QTY as FSH_SALLOC_QTY,
		ORMNG as ORMNG,
		TMS_REF_UUID as TMS_REF_UUID,
		UPDATE_DATE as UPDATE_DATE
    FROM source_data 
),

type_data as (
    SELECT
        _FILENAME,
        _FILEDATE,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		EBELN,
		EBELP,
		ETENS,
		EBTYP,
		EINDT,
		LPEIN,
		UZEIT,
		ERDAT,
		EZEIT,
		MENGE,
		DABMG,
		ESTKZ,
		LOEKZ,
		KZDIS,
		XBLNR,
		VBELN,
		VBELP,
		MPROF,
		EMATN,
		MAHNZ,
		CHARG,
		UECHA,
		REF_ETENS,
		IMWRK,
		VBELN_ST,
		VBELP_ST,
		HANDOVERDATE,
		HANDOVERTIME,
		SGT_SCAT,
		MSGTSTMP,
		CWM_MENGE,
		CWM_DABMG,
		_DATAAGING,
		FSH_SALLOC_QTY,
		ORMNG,
		TMS_REF_UUID,
		UPDATE_DATE
    FROM transform_data 
)
	select * from type_data