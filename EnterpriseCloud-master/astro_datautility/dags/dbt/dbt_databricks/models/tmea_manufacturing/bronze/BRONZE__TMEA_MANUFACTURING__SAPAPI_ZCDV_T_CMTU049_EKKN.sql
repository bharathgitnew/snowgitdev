	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPAPI_ZCDV_T_CMTU049_EKKN',
    	  unique_key = [''],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["EBELN"]', 'STRING') AS EBELN,
		coalesce(LPAD(try_variant_get(JSONFIELD, '$["EBELP"]', 'STRING'),5,'0'),'', 0) AS EBELP,
		coalesce(LPAD(try_variant_get(JSONFIELD, '$["ZEKKN"]', 'STRING'),2,'0'),'', 0) AS ZEKKN,
		try_variant_get(JSONFIELD, '$["LOEKZ"]', 'STRING') AS LOEKZ,
		try_variant_get(JSONFIELD, '$["Aedat"]', 'STRING') AS AEDAT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kflag"]', 'STRING') AS KFLAG, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Menge"]', 'STRING') AS MENGE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Vproz"]', 'STRING') AS VPROZ, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Netwr"]', 'STRING') AS NETWR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["SAKTO"]', 'STRING') AS SAKTO,
		try_variant_get(JSONFIELD, '$["Gsber"]', 'STRING') AS GSBER, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["KOSTL"]', 'STRING') AS KOSTL,
		try_variant_get(JSONFIELD, '$["Projn"]', 'STRING') AS PROJN, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["VBELN"]', 'STRING') AS VBELN,
		try_variant_get(JSONFIELD, '$["VBELP"]', 'STRING') AS VBELP,
		try_variant_get(JSONFIELD, '$["VETEN"]', 'STRING') AS VETEN,
		try_variant_get(JSONFIELD, '$["Kzbrb"]', 'STRING') AS KZBRB, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["ANLN1"]', 'STRING') AS ANLN1,
		try_variant_get(JSONFIELD, '$["ANLN2"]', 'STRING') AS ANLN2,
		try_variant_get(JSONFIELD, '$["AUFNR"]', 'STRING') AS AUFNR,
		try_variant_get(JSONFIELD, '$["Wempf"]', 'STRING') AS WEMPF, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Ablad"]', 'STRING') AS ABLAD, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["KOKRS"]', 'STRING') AS KOKRS,
		try_variant_get(JSONFIELD, '$["Xbkst"]', 'STRING') AS XBKST, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Xbauf"]', 'STRING') AS XBAUF, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Xbpro"]', 'STRING') AS XBPRO, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Erekz"]', 'STRING') AS EREKZ, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kstrg"]', 'STRING') AS KSTRG, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Paobjnr"]', 'STRING') AS PAOBJNR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["PRCTR"]', 'STRING') AS PRCTR,
		try_variant_get(JSONFIELD, '$["PS_PSP_PNR"]', 'STRING') AS PS_PSP_PNR,
		try_variant_get(JSONFIELD, '$["Nplnr"]', 'STRING') AS NPLNR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Aufpl"]', 'STRING') AS AUFPL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Imkey"]', 'STRING') AS IMKEY, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Aplzl"]', 'STRING') AS APLZL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Vptnr"]', 'STRING') AS VPTNR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Fipos"]', 'STRING') AS FIPOS, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Recid"]', 'STRING') AS RECID, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["ZZUPDDT"]', 'STRING') AS ZZUPDDT,
		try_variant_get(JSONFIELD, '$["ZZUPDTM"]', 'STRING') AS ZZUPDTM,
		try_variant_get(JSONFIELD, '$["ZZOFFSETACCOUNT"]', 'STRING') AS ZZOFFSETACCOUNT,
		try_variant_get(JSONFIELD, '$["ZZOFFSETDEPART"]', 'STRING') AS ZZOFFSETDEPART,
		try_variant_get(JSONFIELD, '$["ZZOFFSETWBS"]', 'STRING') AS ZZOFFSETWBS,
		try_variant_get(JSONFIELD, '$["ZZCORPRATNINFO"]', 'STRING') AS ZZCORPRATNINFO,
		try_variant_get(JSONFIELD, '$["ZZCORPORGRINFO"]', 'STRING') AS ZZCORPORGRINFO,
		try_variant_get(JSONFIELD, '$["ZZMATCHRESLT"]', 'STRING') AS ZZMATCHRESLT,
		try_variant_get(JSONFIELD, '$["ZZBDKEY"]', 'STRING') AS ZZBDKEY,
		try_variant_get(JSONFIELD, '$["ZZSEGMENTX"]', 'STRING') AS ZZSEGMENTX,
		try_variant_get(JSONFIELD, '$["ZZSEGMENTY"]', 'STRING') AS ZZSEGMENTY,
		try_variant_get(JSONFIELD, '$["ZZSEGMENTZ"]', 'STRING') AS ZZSEGMENTZ,
		try_variant_get(JSONFIELD, '$["Zzcontact"]', 'STRING') AS ZZCONTACT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Dummy_Incl_Eew_Cobl"]', 'STRING') AS DUMMY_INCL_EEW_COBL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Fistl"]', 'STRING') AS FISTL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Geber"]', 'STRING') AS GEBER, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Fkber"]', 'STRING') AS FKBER, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Dabrz"]', 'STRING') AS DABRZ, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Aufpl_Ord"]', 'STRING') AS AUFPL_ORD, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Aplzl_Ord"]', 'STRING') AS APLZL_ORD, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Mwskz"]', 'STRING') AS MWSKZ, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Txjcd"]', 'STRING') AS TXJCD, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Navnw"]', 'STRING') AS NAVNW, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kblnr"]', 'STRING') AS KBLNR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kblpos"]', 'STRING') AS KBLPOS, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Lstar"]', 'STRING') AS LSTAR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Prznr"]', 'STRING') AS PRZNR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Grant_Nbr"]', 'STRING') AS GRANT_NBR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Budget_Pd"]', 'STRING') AS BUDGET_PD, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Fm_Split_Batch"]', 'STRING') AS FM_SPLIT_BATCH, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Fm_Split_Begru"]', 'STRING') AS FM_SPLIT_BEGRU, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Aa_Final_Ind"]', 'STRING') AS AA_FINAL_IND, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Aa_Final_Reason"]', 'STRING') AS AA_FINAL_REASON, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Aa_Final_Qty"]', 'STRING') AS AA_FINAL_QTY, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Aa_Final_Qty_F"]', 'STRING') AS AA_FINAL_QTY_F, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Menge_F"]', 'STRING') AS MENGE_F, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Fmfgus_Key"]', 'STRING') AS FMFGUS_KEY, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["_Dataaging"]', 'STRING') AS _DATAAGING, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Egrup"]', 'STRING') AS EGRUP, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Vname"]', 'STRING') AS VNAME, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kblnr_Cab"]', 'STRING') AS KBLNR_CAB, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kblpos_Cab"]', 'STRING') AS KBLPOS_CAB, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Tcobjnr"]', 'STRING') AS TCOBJNR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Dateofservice"]', 'STRING') AS DATEOFSERVICE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Notaxcorr"]', 'STRING') AS NOTAXCORR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Diffoptrate"]', 'STRING') AS DIFFOPTRATE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Hasdiffoptrate"]', 'STRING') AS HASDIFFOPTRATE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["update_time"]', 'STRING') AS UPDATE_TIME  -- No Mapping in GMX
    from {{ source('SAPH','SAP_MMT_EV_EKKN') }}
		{% if is_tel_incremental() %}
			WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01')
		{% endif %}
        QUALIFY (ROW_NUMBER() OVER (
			PARTITION BY 
				try_variant_get(JSONFIELD, '$["EBELN"]', 'STRING'),
				coalesce(LPAD(try_variant_get(JSONFIELD, '$["EBELP"]', 'STRING'),5,'0'),'', 0),
				coalesce(LPAD(try_variant_get(JSONFIELD, '$["ZEKKN"]', 'STRING'),2,'0'),'', 0)
		ORDER BY _FILEDATE DESC, _UPLOADDATE DESC)) = 1
	),
	
	transform_data as (
    SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
		EBELN as EBELN,
		coalesce(LPAD(`EBELP`,5,'0'),'', 0) as `EBELP`,
		coalesce(LPAD(`ZEKKN`,2,'0'),'', 0) as `ZEKKN`,
		Case when `LOEKZ`='X' then 'true' else 'false' end as `LOEKZ`,
		AEDAT as AEDAT,
		KFLAG as KFLAG,
		MENGE as MENGE,
		VPROZ as VPROZ,
		NETWR as NETWR,
		coalesce(`SAKTO`,'', 0) as `SAKTO`,
		GSBER as GSBER,
		coalesce(`KOSTL`,'', 0) as `KOSTL`,
		PROJN as PROJN,
		coalesce(`VBELN`,'', 0) as `VBELN`,
		LPAD(coalesce(`VBELP`,'', 0),6,'0') as `VBELP`,
		LPAD(coalesce(`VETEN`,'', 0),4,'0') as `VETEN`,
		KZBRB as KZBRB,
		coalesce(`ANLN1`,'', 0) as `ANLN1`,
		coalesce(`ANLN2`,'', 0) as `ANLN2`,
		coalesce(`AUFNR`,'', 0) as `AUFNR`,
		WEMPF as WEMPF,
		ABLAD as ABLAD,
		coalesce(`KOKRS`,'', 0) as `KOKRS`,
		XBKST as XBKST,
		XBAUF as XBAUF,
		XBPRO as XBPRO,
		EREKZ as EREKZ,
		KSTRG as KSTRG,
		PAOBJNR as PAOBJNR,
		coalesce(`PRCTR`,'', 0) as `PRCTR`,
		PS_PSP_PNR as PS_PSP_PNR,
		NPLNR as NPLNR,
		AUFPL as AUFPL,
		IMKEY as IMKEY,
		APLZL as APLZL,
		VPTNR as VPTNR,
		FIPOS as FIPOS,
		RECID as RECID,
		LPAD(coalesce(`ZZUPDDT`,'', 0),8,'0') as `ZZUPDDT`,
		REGEXP_REPLACE(`ZZUPDTM`,':') as `ZZUPDTM`,
		coalesce(`ZZOFFSETACCOUNT`,'', 0) as `ZZOFFSETACCOUNT`,
		coalesce(`ZZOFFSETDEPART`,'', 0) as `ZZOFFSETDEPART`,
		coalesce(`ZZOFFSETWBS`,'', 0) as `ZZOFFSETWBS`,
		coalesce(`ZZCORPRATNINFO`,'', 0) as `ZZCORPRATNINFO`,
		coalesce(`ZZCORPORGRINFO`,'', 0) as `ZZCORPORGRINFO`,
		coalesce(`ZZMATCHRESLT`,'', 0) as `ZZMATCHRESLT`,
		coalesce(`ZZBDKEY`,'', 0) as `ZZBDKEY`,
		coalesce(`ZZSEGMENTX`,'', 0) as `ZZSEGMENTX`,
		coalesce(`ZZSEGMENTY`,'', 0) as `ZZSEGMENTY`,
		coalesce(`ZZSEGMENTZ`,'', 0) as `ZZSEGMENTZ`,
		ZZCONTACT as ZZCONTACT,
		DUMMY_INCL_EEW_COBL as DUMMY_INCL_EEW_COBL,
		FISTL as FISTL,
		GEBER as GEBER,
		FKBER as FKBER,
		DABRZ as DABRZ,
		AUFPL_ORD as AUFPL_ORD,
		APLZL_ORD as APLZL_ORD,
		MWSKZ as MWSKZ,
		TXJCD as TXJCD,
		NAVNW as NAVNW,
		KBLNR as KBLNR,
		KBLPOS as KBLPOS,
		LSTAR as LSTAR,
		PRZNR as PRZNR,
		GRANT_NBR as GRANT_NBR,
		BUDGET_PD as BUDGET_PD,
		FM_SPLIT_BATCH as FM_SPLIT_BATCH,
		FM_SPLIT_BEGRU as FM_SPLIT_BEGRU,
		AA_FINAL_IND as AA_FINAL_IND,
		AA_FINAL_REASON as AA_FINAL_REASON,
		AA_FINAL_QTY as AA_FINAL_QTY,
		AA_FINAL_QTY_F as AA_FINAL_QTY_F,
		MENGE_F as MENGE_F,
		FMFGUS_KEY as FMFGUS_KEY,
		_DATAAGING as _DATAAGING,
		EGRUP as EGRUP,
		VNAME as VNAME,
		KBLNR_CAB as KBLNR_CAB,
		KBLPOS_CAB as KBLPOS_CAB,
		TCOBJNR as TCOBJNR,
		DATEOFSERVICE as DATEOFSERVICE,
		NOTAXCORR as NOTAXCORR,
		DIFFOPTRATE as DIFFOPTRATE,
		HASDIFFOPTRATE as HASDIFFOPTRATE,
		UPDATE_DATE as UPDATE_DATE,
		UPDATE_TIME as UPDATE_TIME
    FROM source_data 
),

type_data as (
    SELECT
        _AUDIT_LOG_ID,
        _ROW_HASH,
        _FILEDATE,
        _FILENAME,
		EBELN,
		EBELP,
		ZEKKN,
		LOEKZ,
		AEDAT,
		KFLAG,
		MENGE,
		VPROZ,
		NETWR,
		SAKTO,
		GSBER,
		KOSTL,
		PROJN,
		VBELN,
		VBELP,
		VETEN,
		KZBRB,
		ANLN1,
		ANLN2,
		AUFNR,
		WEMPF,
		ABLAD,
		KOKRS,
		XBKST,
		XBAUF,
		XBPRO,
		EREKZ,
		KSTRG,
		PAOBJNR,
		PRCTR,
		PS_PSP_PNR,
		NPLNR,
		AUFPL,
		IMKEY,
		APLZL,
		VPTNR,
		FIPOS,
		RECID,
		ZZUPDDT,
		ZZUPDTM,
		ZZOFFSETACCOUNT,
		ZZOFFSETDEPART,
		ZZOFFSETWBS,
		ZZCORPRATNINFO,
		ZZCORPORGRINFO,
		ZZMATCHRESLT,
		ZZBDKEY,
		ZZSEGMENTX,
		ZZSEGMENTY,
		ZZSEGMENTZ,
		ZZCONTACT,
		DUMMY_INCL_EEW_COBL,
		FISTL,
		GEBER,
		FKBER,
		DABRZ,
		AUFPL_ORD,
		APLZL_ORD,
		MWSKZ,
		TXJCD,
		NAVNW,
		KBLNR,
		KBLPOS,
		LSTAR,
		PRZNR,
		GRANT_NBR,
		BUDGET_PD,
		FM_SPLIT_BATCH,
		FM_SPLIT_BEGRU,
		AA_FINAL_IND,
		AA_FINAL_REASON,
		AA_FINAL_QTY,
		AA_FINAL_QTY_F,
		MENGE_F,
		FMFGUS_KEY,
		_DATAAGING,
		EGRUP,
		VNAME,
		KBLNR_CAB,
		KBLPOS_CAB,
		TCOBJNR,
		DATEOFSERVICE,
		NOTAXCORR,
		DIFFOPTRATE,
		HASDIFFOPTRATE
    FROM transform_data 
)

	select * from type_data