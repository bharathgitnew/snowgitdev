/************
Model file generated from SAPAPIUtility
*************/


{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='ZCDV_T_CMTU036_CSKS'
) }}

with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["KOKRS"]', 'STRING') AS KOKRS,
		try_variant_get(JSONFIELD, '$["KOSTL"]', 'STRING') AS KOSTL,
		try_variant_get(JSONFIELD, '$["DATBI"]', 'STRING') AS DATBI,
		try_variant_get(JSONFIELD, '$["DATAB"]', 'STRING') AS DATAB,
		try_variant_get(JSONFIELD, '$["BKZKP"]', 'STRING') AS BKZKP,
		try_variant_get(JSONFIELD, '$["PKZKP"]', 'STRING') AS PKZKP,
		try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS BUKRS,
		try_variant_get(JSONFIELD, '$["GSBER"]', 'STRING') AS GSBER,
		try_variant_get(JSONFIELD, '$["KOSAR"]', 'STRING') AS KOSAR,
		try_variant_get(JSONFIELD, '$["VERAK"]', 'STRING') AS VERAK,
		try_variant_get(JSONFIELD, '$["Verak_User"]', 'STRING') AS VERAK_USER, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS WAERS,
		try_variant_get(JSONFIELD, '$["Kalsm"]', 'STRING') AS KALSM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Txjcd"]', 'STRING') AS TXJCD, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["PRCTR"]', 'STRING') AS PRCTR,
		try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS WERKS,
		try_variant_get(JSONFIELD, '$["LOGSYSTEM"]', 'STRING') AS LOGSYSTEM,
		try_variant_get(JSONFIELD, '$["ERSDA"]', 'STRING') AS ERSDA,
		try_variant_get(JSONFIELD, '$["USNAM"]', 'STRING') AS USNAM,
		try_variant_get(JSONFIELD, '$["BKZKS"]', 'STRING') AS BKZKS,
		try_variant_get(JSONFIELD, '$["BKZER"]', 'STRING') AS BKZER,
		try_variant_get(JSONFIELD, '$["BKZOB"]', 'STRING') AS BKZOB,
		try_variant_get(JSONFIELD, '$["PKZKS"]', 'STRING') AS PKZKS,
		try_variant_get(JSONFIELD, '$["PKZER"]', 'STRING') AS PKZER,
		try_variant_get(JSONFIELD, '$["Vmeth"]', 'STRING') AS VMETH, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Mgefl"]', 'STRING') AS MGEFL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["ABTEI"]', 'STRING') AS ABTEI,
		try_variant_get(JSONFIELD, '$["Nkost"]', 'STRING') AS NKOST, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kvewe"]', 'STRING') AS KVEWE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kappl"]', 'STRING') AS KAPPL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["KOSZSCHL"]', 'STRING') AS KOSZSCHL,
		try_variant_get(JSONFIELD, '$["LAND1"]', 'STRING') AS LAND1,
		try_variant_get(JSONFIELD, '$["Anred"]', 'STRING') AS ANRED, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Name1"]', 'STRING') AS NAME1, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Name2"]', 'STRING') AS NAME2, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Name3"]', 'STRING') AS NAME3, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Name4"]', 'STRING') AS NAME4, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Ort01"]', 'STRING') AS ORT01, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Ort02"]', 'STRING') AS ORT02, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Stras"]', 'STRING') AS STRAS, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Pfach"]', 'STRING') AS PFACH, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Pstlz"]', 'STRING') AS PSTLZ, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Pstl2"]', 'STRING') AS PSTL2, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Regio"]', 'STRING') AS REGIO, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Spras"]', 'STRING') AS SPRAS, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Telbx"]', 'STRING') AS TELBX, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Telf1"]', 'STRING') AS TELF1, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Telf2"]', 'STRING') AS TELF2, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Telfx"]', 'STRING') AS TELFX, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Teltx"]', 'STRING') AS TELTX, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Telx1"]', 'STRING') AS TELX1, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Datlt"]', 'STRING') AS DATLT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Drnam"]', 'STRING') AS DRNAM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["KHINR"]', 'STRING') AS KHINR,
		try_variant_get(JSONFIELD, '$["CCKEY"]', 'STRING') AS CCKEY,
		try_variant_get(JSONFIELD, '$["KOMPL"]', 'STRING') AS KOMPL,
		try_variant_get(JSONFIELD, '$["STAKZ"]', 'STRING') AS STAKZ,
		try_variant_get(JSONFIELD, '$["OBJNR"]', 'STRING') AS OBJNR,
		try_variant_get(JSONFIELD, '$["Funkt"]', 'STRING') AS FUNKT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Afunk"]', 'STRING') AS AFUNK, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cpi_Templ"]', 'STRING') AS CPI_TEMPL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cpd_Templ"]', 'STRING') AS CPD_TEMPL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Func_Area"]', 'STRING') AS FUNC_AREA, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Sci_Templ"]', 'STRING') AS SCI_TEMPL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Scd_Templ"]', 'STRING') AS SCD_TEMPL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Ski_Templ"]', 'STRING') AS SKI_TEMPL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Skd_Templ"]', 'STRING') AS SKD_TEMPL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Eew_Csks_Ps_Dummy"]', 'STRING') AS EEW_CSKS_PS_DUMMY, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Vname"]', 'STRING') AS VNAME, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Recid"]', 'STRING') AS RECID, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Etype"]', 'STRING') AS ETYPE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Jv_Otype"]', 'STRING') AS JV_OTYPE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Jv_Jibcl"]', 'STRING') AS JV_JIBCL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Jv_Jibsa"]', 'STRING') AS JV_JIBSA, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Ferc_Ind"]', 'STRING') AS FERC_IND, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS UPDATE_DATE -- No Mapping in GMX
    FROM {{ source('SAPH','SAP_COM_EV_CSKS') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_COM_EV_CSKS'
        )	
QUALIFY ROW_NUMBER() OVER ( PARTITION BY DATBI, KOKRS, KOSTL ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
),

transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		MANDT as MANDT,
		KOKRS as KOKRS,
		KOSTL as KOSTL,
		COALESCE(REGEXP_REPLACE(try_to_date(`DATBI`),'-',''),'') as `DATBI`,
		COALESCE(REGEXP_REPLACE(try_to_date(`DATAB`),'-',''),'') as `DATAB`,
		BKZKP as BKZKP,
		PKZKP as PKZKP,
		BUKRS as BUKRS,
		GSBER as GSBER,
		KOSAR as KOSAR,
		VERAK as VERAK,
		VERAK_USER as VERAK_USER,
		WAERS as WAERS,
		KALSM as KALSM,
		TXJCD as TXJCD,
		PRCTR as PRCTR,
		WERKS as WERKS,
		LOGSYSTEM as LOGSYSTEM,
		COALESCE(REGEXP_REPLACE(try_to_date(`ERSDA`),'-',''),'') as `ERSDA`,
		USNAM as USNAM,
		BKZKS as BKZKS,
		BKZER as BKZER,
		BKZOB as BKZOB,
		PKZKS as PKZKS,
		PKZER as PKZER,
		VMETH as VMETH,
		MGEFL as MGEFL,
		ABTEI as ABTEI,
		NKOST as NKOST,
		KVEWE as KVEWE,
		KAPPL as KAPPL,
		KOSZSCHL as KOSZSCHL,
		LAND1 as LAND1,
		ANRED as ANRED,
		NAME1 as NAME1,
		NAME2 as NAME2,
		NAME3 as NAME3,
		NAME4 as NAME4,
		ORT01 as ORT01,
		ORT02 as ORT02,
		STRAS as STRAS,
		PFACH as PFACH,
		PSTLZ as PSTLZ,
		PSTL2 as PSTL2,
		REGIO as REGIO,
		SPRAS as SPRAS,
		TELBX as TELBX,
		TELF1 as TELF1,
		TELF2 as TELF2,
		TELFX as TELFX,
		TELTX as TELTX,
		TELX1 as TELX1,
		DATLT as DATLT,
		DRNAM as DRNAM,
		KHINR as KHINR,
		CCKEY as CCKEY,
		KOMPL as KOMPL,
		STAKZ as STAKZ,
		OBJNR as OBJNR,
		FUNKT as FUNKT,
		AFUNK as AFUNK,
		CPI_TEMPL as CPI_TEMPL,
		CPD_TEMPL as CPD_TEMPL,
		FUNC_AREA as FUNC_AREA,
		SCI_TEMPL as SCI_TEMPL,
		SCD_TEMPL as SCD_TEMPL,
		SKI_TEMPL as SKI_TEMPL,
		SKD_TEMPL as SKD_TEMPL,
		-- .INCLUDE as .INCLUDE,
		EEW_CSKS_PS_DUMMY as EEW_CSKS_PS_DUMMY,
		VNAME as VNAME,
		RECID as RECID,
		ETYPE as ETYPE,
		JV_OTYPE as JV_OTYPE,
		JV_JIBCL as JV_JIBCL,
		JV_JIBSA as JV_JIBSA,
		FERC_IND as FERC_IND,
		TO_CHAR(TO_DATE(UPDATE_DATE), 'yyyyMMdd') AS UPDATE_DATE
    FROM source_data 
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		MANDT,
		KOKRS,
		KOSTL,
		DATBI,
		DATAB,
		BKZKP,
		PKZKP,
		BUKRS,
		GSBER,
		KOSAR,
		VERAK,
		VERAK_USER,
		WAERS,
		KALSM,
		TXJCD,
		PRCTR,
		WERKS,
		LOGSYSTEM,
		ERSDA,
		USNAM,
		BKZKS,
		BKZER,
		BKZOB,
		PKZKS,
		PKZER,
		VMETH,
		MGEFL,
		ABTEI,
		NKOST,
		KVEWE,
		KAPPL,
		KOSZSCHL,
		LAND1,
		ANRED,
		NAME1,
		NAME2,
		NAME3,
		NAME4,
		ORT01,
		ORT02,
		STRAS,
		PFACH,
		PSTLZ,
		PSTL2,
		REGIO,
		SPRAS,
		TELBX,
		TELF1,
		TELF2,
		TELFX,
		TELTX,
		TELX1,
		DATLT,
		DRNAM,
		KHINR,
		CCKEY,
		KOMPL,
		STAKZ,
		OBJNR,
		FUNKT,
		AFUNK,
		CPI_TEMPL,
		CPD_TEMPL,
		FUNC_AREA,
		SCI_TEMPL,
		SCD_TEMPL,
		SKI_TEMPL,
		SKD_TEMPL,
		-- .INCLUDE,
		EEW_CSKS_PS_DUMMY,
		VNAME,
		RECID,
		ETYPE,
		JV_OTYPE,
		JV_JIBCL,
		JV_JIBSA,
		FERC_IND,
		UPDATE_DATE
    FROM transform_data 
)

	select * from type_data