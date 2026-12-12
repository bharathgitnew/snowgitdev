/************
	Model file generated from SAPAPIUtility
	*************/


	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPAPI_ZCDV_T_CMTU103_MATDOC_EXTRACT',
    	  unique_key = [''],
    	  transient=false
) }}

	with source_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		LPAD(try_variant_get(JSONFIELD, '$["KEY1"]', 'STRING'),8,'0') AS KEY1,
 	 	try_variant_get(JSONFIELD, '$["KEY2"]', 'STRING') AS KEY2,
 	 	try_variant_get(JSONFIELD, '$["KEY3"]', 'STRING') AS KEY3,
 	 	try_variant_get(JSONFIELD, '$["KEY4"]', 'STRING') AS KEY4,
 	 	try_variant_get(JSONFIELD, '$["KEY5"]', 'STRING') AS KEY5,
 	 	try_variant_get(JSONFIELD, '$["KEY6"]', 'STRING') AS KEY6,
 	 	try_variant_get(JSONFIELD, '$["RECORD_TYPE"]', 'STRING') AS `RECORDTYPE`,
 	 	try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`,
 	 	try_variant_get(JSONFIELD, '$["MATBF"]', 'STRING') AS `MATBF`,
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`,
 	 	try_variant_get(JSONFIELD, '$["LGORT_SID"]', 'STRING') AS `LGORTSID`,
 	 	try_variant_get(JSONFIELD, '$["CHARG_SID"]', 'STRING') AS `CHARGSID`,
 	 	try_variant_get(JSONFIELD, '$["LIFNR_SID"]', 'STRING') AS `LIFNRSID`,
 	 	try_variant_get(JSONFIELD, '$["MAT_KDAUF"]', 'STRING') AS `MATKDAUF`,
 	 	try_variant_get(JSONFIELD, '$["MAT_KDPOS"]', 'STRING') AS `MATKDPOS`,
 	 	try_variant_get(JSONFIELD, '$["MAT_PSPNR"]', 'STRING') AS `MATPSPNR`,
 	 	try_variant_get(JSONFIELD, '$["KUNNR_SID"]', 'STRING') AS `KUNNRSID`,
 	 	try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING') AS `SOBKZ`,
 	 	try_variant_get(JSONFIELD, '$["LBBSA_SID"]', 'STRING') AS `LBBSASID`,
 	 	try_variant_get(JSONFIELD, '$["DISUB_OWNER_SID"]', 'STRING') AS `DISUBOWNERSID`,
 	 	try_variant_get(JSONFIELD, '$["PERIV"]', 'STRING') AS `PERIV`,
 	 	try_variant_get(JSONFIELD, '$["GJPER"]', 'STRING') AS `GJPER`,
 	 	try_variant_get(JSONFIELD, '$["GJPER_CURR_PER"]', 'STRING') AS `GJPERCURRPER`,
 	 	try_variant_get(JSONFIELD, '$["STOCK_IND_L2"]', 'STRING') AS `STOCKINDL2`,
 	 	try_variant_get(JSONFIELD, '$["STOCK_VKWRT_L1"]', 'STRING') AS `STOCKVKWRTL1`,
 	 	try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS `WAERS`,
 	 	try_variant_get(JSONFIELD, '$["STOCK_VKWRT_L2"]', 'STRING') AS `STOCKVKWRTL2`,
 	 	try_variant_get(JSONFIELD, '$["STOCK_QTY_L1"]', 'STRING') AS `STOCKQTYL1`,
 	 	try_variant_get(JSONFIELD, '$["MEINS"]', 'STRING') AS `MEINS`,
 	 	try_variant_get(JSONFIELD, '$["STOCK_QTY_L2"]', 'STRING') AS `STOCKQTYL2`,
 	 	try_variant_get(JSONFIELD, '$["/CWM/STOCK_QTY_L1"]', 'STRING') AS `CWM_STOCK_QTY_L1`,
 	 	try_variant_get(JSONFIELD, '$["/CWM/MEINS_SID"]', 'STRING') AS `CWM_MEINS_SID`,
 	 	try_variant_get(JSONFIELD, '$["/CWM/STOCK_QTY_L2"]', 'STRING') AS `CWM_STOCK_QTY_L2`,
 	 	try_variant_get(JSONFIELD, '$["KZBWS"]', 'STRING') AS `KZBWS`,
 	 	try_variant_get(JSONFIELD, '$["XOBEW"]', 'STRING') AS `XOBEW`,
 	 	try_variant_get(JSONFIELD, '$["CONSUMPTION_QTY"]', 'STRING') AS `CONSUMPTIONQTY`,
 	 	try_variant_get(JSONFIELD, '$["/CWM/MEINS"]', 'STRING') AS `CWM_MEINS`,
 	 	try_variant_get(JSONFIELD, '$["/CWM/CONSUMPTION_QTY"]', 'STRING') AS `CWM_CONSUMPTION_QTY`
    from {{ source('SAPH','SAP_US_MMT_EV_MATDOC_EXTRACT_GMX') }}
    WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_US_MMT_EV_MATDOC_EXTRACT_GMX'
        )
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY KEY1,KEY2,KEY3,KEY4,KEY5,KEY6 ORDER BY _FILEDATE DESC, _UPLOADDATE DESC )) = 1
	),

	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		MANDT as MANDT,
		KEY1 as KEY1,
		KEY2 as KEY2,
		KEY3 as KEY3,
		KEY4 as KEY4,
		KEY5 as KEY5,
		KEY6 as KEY6,
		RECORDTYPE as RECORDTYPE,
		BUKRS as BUKRS,
		MATBF as MATBF,
		coalesce(`WERKS`,'', 0) as `WERKS`,
		coalesce(`LGORTSID`,'', 0) as `LGORTSID`,
		CHARGSID as CHARGSID,
		LIFNRSID as LIFNRSID,
		MATKDAUF as MATKDAUF,
		MATKDPOS as MATKDPOS,
		MATPSPNR as MATPSPNR,
		KUNNRSID as KUNNRSID,
		coalesce(`SOBKZ`,'', 0) as `SOBKZ`,
		coalesce(LPAD(`LBBSASID`,2,'0'),'', 0) as `LBBSASID`,
		DISUBOWNERSID as DISUBOWNERSID,
		PERIV as PERIV,
		GJPER as GJPER,
		GJPERCURRPER as GJPERCURRPER,
		coalesce(`STOCKINDL2`,'', 0) as `STOCKINDL2`,
		STOCKVKWRTL1 as STOCKVKWRTL1,
		STOCKVKWRTL2 as STOCKVKWRTL2,
		STOCKQTYL1 as STOCKQTYL1,
		STOCKQTYL2 as STOCKQTYL2,
		CWM_STOCK_QTY_L1 as CWM_STOCK_QTY_L1,
		CWM_STOCK_QTY_L2 as CWM_STOCK_QTY_L2,
		KZBWS as KZBWS,
		XOBEW as XOBEW,
		coalesce(`MEINS`,'', 0) as `MEINS`,
		WAERS as WAERS,
		CONSUMPTIONQTY as CONSUMPTIONQTY,
		CWM_MEINS as CWM_MEINS,
		CWM_CONSUMPTION_QTY as CWM_CONSUMPTION_QTY,
		CWM_MEINS_SID as CWM_MEINS_SID
    FROM source_data
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		MANDT,
		KEY1,
		KEY2,
		KEY3,
		KEY4,
		KEY5,
		KEY6,
		RECORDTYPE,
		BUKRS,
		MATBF,
		WERKS,
		LGORTSID,
		CHARGSID,
		LIFNRSID,
		MATKDAUF,
		MATKDPOS,
		MATPSPNR,
		KUNNRSID,
		SOBKZ,
		LBBSASID,
		DISUBOWNERSID,
		PERIV,
		GJPER,
		GJPERCURRPER,
		STOCKINDL2,
		STOCKVKWRTL1,
		STOCKVKWRTL2,
		STOCKQTYL1,
		STOCKQTYL2,
		CWM_STOCK_QTY_L1,
		CWM_STOCK_QTY_L2,
		KZBWS,
		XOBEW,
		MEINS,
		WAERS,
		CONSUMPTIONQTY,
		CWM_MEINS,
		CWM_CONSUMPTION_QTY,
		CWM_MEINS_SID
    FROM transform_data
)

	select * from type_data