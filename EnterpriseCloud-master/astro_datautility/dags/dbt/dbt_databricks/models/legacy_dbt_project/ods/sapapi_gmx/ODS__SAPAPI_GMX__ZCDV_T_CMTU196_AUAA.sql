/************
	Model file generated from SAPAPIUtility
	*************/


{{ config(
	materialized='incremental',
	incremental_strategy='merge',
	alias='ZCDV_T_CMTU196_AUAA',
	unique_key = ['LFDNR','BELNR'],
	tags=["finance_gmx"],
	transient=false
) }}

	with source_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["Kostl"]', 'STRING') AS KOSTL,
		try_variant_get(JSONFIELD, '$["Pspnr_new"]', 'STRING') AS PSPNR_NEW,
		try_variant_get(JSONFIELD, '$["Vname"]', 'STRING') AS VNAME,
		try_variant_get(JSONFIELD, '$["Recid"]', 'STRING') AS RECID,
		try_variant_get(JSONFIELD, '$["Egrup"]', 'STRING') AS EGRUP,
		try_variant_get(JSONFIELD, '$["Copar"]', 'STRING') AS COPAR,
		try_variant_get(JSONFIELD, '$["Bwtar"]', 'STRING') AS BWTAR,
		try_variant_get(JSONFIELD, '$["Kstrg"]', 'STRING') AS KSTRG,
		try_variant_get(JSONFIELD, '$["Nplnr"]', 'STRING') AS NPLNR,
		try_variant_get(JSONFIELD, '$["Kdauf"]', 'STRING') AS KDAUF,
		try_variant_get(JSONFIELD, '$["Etype"]', 'STRING') AS ETYPE,
		try_variant_get(JSONFIELD, '$["Rifind"]', 'STRING') AS RIFIND,
		try_variant_get(JSONFIELD, '$["Prznr"]', 'STRING') AS PRZNR,
		try_variant_get(JSONFIELD, '$["Imkey"]', 'STRING') AS IMKEY,
		try_variant_get(JSONFIELD, '$["Dabrz"]', 'STRING') AS DABRZ,
		try_variant_get(JSONFIELD, '$["Geinh"]', 'STRING') AS GEINH,
		try_variant_get(JSONFIELD, '$["Anbwa"]', 'STRING') AS ANBWA,
		try_variant_get(JSONFIELD, '$["PAOBJNR"]', 'STRING') AS PAOBJNR,
		try_variant_get(JSONFIELD, '$["PSPNR"]', 'STRING') AS PSPNR,
		try_variant_get(JSONFIELD, '$["ANLN1"]', 'STRING') AS ANLN1,
		try_variant_get(JSONFIELD, '$["ANLN2"]', 'STRING') AS ANLN2,
		try_variant_get(JSONFIELD, '$["COOBJNR"]', 'STRING') AS COOBJNR,
		try_variant_get(JSONFIELD, '$["LFDNR"]', 'STRING') AS LFDNR,
		try_variant_get(JSONFIELD, '$["KDPOS"]', 'STRING') AS KDPOS,
		try_variant_get(JSONFIELD, '$["PRCTR"]', 'STRING') AS PRCTR,
		try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS PSL_UPDDATE,
		try_variant_get(JSONFIELD, '$["AUFNR"]', 'STRING') AS AUFNR,
		try_variant_get(JSONFIELD, '$["GMENG"]', 'STRING') AS GMENG,
		try_variant_get(JSONFIELD, '$["KOKRS"]', 'STRING') AS KOKRS,
		try_variant_get(JSONFIELD, '$["APLZL"]', 'STRING') AS APLZL,
		try_variant_get(JSONFIELD, '$["BELNR"]', 'STRING') AS BELNR,
		try_variant_get(JSONFIELD, '$["ERLKZ"]', 'STRING') AS ERLKZ,
		try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS WERKS,
		try_variant_get(JSONFIELD, '$["LSQTY"]', 'STRING') AS LSQTY,
		try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS WAERS,
		try_variant_get(JSONFIELD, '$["SAKNR"]', 'STRING') AS SAKNR,
		try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS DELFLAG,
		try_variant_get(JSONFIELD, '$["EMTYP"]', 'STRING') AS EMTYP,
		try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS PSL_INSDATE,
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS MATNR,
		try_variant_get(JSONFIELD, '$["AUFPL"]', 'STRING') AS AUFPL,
		try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS BUKRS,
		try_variant_get(JSONFIELD, '$["POSNR"]', 'STRING') AS POSNR,
		try_variant_get(JSONFIELD, '$["GSBER"]', 'STRING') AS GSBER,
		try_variant_get(JSONFIELD, '$["SCOPE"]', 'STRING') AS SCOPE
    FROM {{ source('SAPH','SAP_PPT_EV_AUAA') }}
    {% if is_incremental() %}WHERE  _FILEDATE > IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY LFDNR,BELNR  ORDER BY _FILEDATE DESC )) = 1
	),

-- 	PRPS AS (   --tech debt of prps table
--     SELECT
--         PSPNR_NEW,
--         POSKI
--     FROM {{ ref('ODS__SAPAPI__ZCDV_T_CMTU040_PRPS') }} AS PRPS
-- ),

	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me') AS _ROW_HASH,
		BELNR as BELNR,
		EMTYP as EMTYP,
		BUKRS as BUKRS,
		KOSTL as KOSTL,
		VNAME as VNAME,
		RECID as RECID,
		EGRUP as EGRUP,
		COPAR as COPAR,
		BWTAR as BWTAR,
		KSTRG as KSTRG,
		NPLNR as NPLNR,
		KDAUF as KDAUF,
		ETYPE as ETYPE,
		RIFIND as RIFIND,
		PRZNR as PRZNR,
		IMKEY as IMKEY,
		DABRZ as DABRZ,
		GMENG as GMENG,
		GEINH as GEINH,
		LSQTY as LSQTY,
		ANBWA as ANBWA,
		sd.PSPNR,
    	--prps.PSPNR_NEW,  --tech debt of prps table
    coalesce(`PAOBJNR`,'', 0) as `PAOBJNR`,
		coalesce(`ANLN1`,'', 0) as `ANLN1`,
    coalesce(`ANLN2`,'', 0) as `ANLN2`,
		coalesce(`COOBJNR`,'', 0) as `COOBJNR`,
		LPAD(coalesce(`LFDNR`,'', 0),4,'0') as `LFDNR`,
		LPAD(coalesce(`KDPOS`,'', 0),6,'0') as `KDPOS`,
		coalesce(`PRCTR`,'', 0) as `PRCTR`,
		coalesce(`AUFNR`,'', 0) as `AUFNR`,
		coalesce(`KOKRS`,'', 0) as `KOKRS`,
		LPAD(coalesce(`APLZL`,'', 0),8,'0') as `APLZL`,
		coalesce(`ERLKZ`,'', 0) as `ERLKZ`,
		coalesce(`WERKS`,'', 0) as `WERKS`,
		coalesce(`WAERS`,'', 0) as `WAERS`,
		coalesce(`SAKNR`,'', 0) as `SAKNR`,
		coalesce(`MATNR`,'', 0) as `MATNR`,
		LPAD(coalesce(`AUFPL`,'', 0),10,'0') as `AUFPL`,
		LPAD(coalesce(`POSNR`,'', 0),4,'0') as `POSNR`,
		LPAD(coalesce(`GSBER`,'', 0),4,'0') as `GSBER`,
    coalesce(`SCOPE`,'', 0) as `SCOPE`
    FROM SOURCE_DATA sd
    -- left join prps prps  --tech debt of prps table
    -- on sd.PSPNR = prps.POSKI
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        AUDIT_LOG_ID,
        _ROW_HASH,
		BELNR,
		LFDNR,
		EMTYP,
		KOKRS,
		BUKRS,
		WERKS,
		SAKNR,
		KOSTL,
		AUFNR,
		PSPNR,
		ANLN1,
		ANLN2,
		MATNR,
		PAOBJNR,
		PRCTR,
		WAERS,
		COOBJNR,
		GSBER,
		VNAME,
		RECID,
		EGRUP,
		COPAR,
		BWTAR,
		KSTRG,
		NPLNR,
		AUFPL,
		APLZL,
		KDAUF,
		KDPOS,
		ETYPE,
		RIFIND,
		SCOPE,
		POSNR,
		ERLKZ,
		PRZNR,
		IMKEY,
		DABRZ,
		GMENG,
		GEINH,
		LSQTY,
		ANBWA
		--PSPNR_NEW   --tech debt of prps table
    FROM transform_data
)

	select * from type_data