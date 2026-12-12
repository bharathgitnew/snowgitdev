/************
Model file generated from SAPAPIUtility
*************/


{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
    	  alias='SAPAPI_ZCDV_T_CMTU035_CEPC',
    	  transient=false	
) }} 

with source_data as ( 
    SELECT
        _FILENAME,
        _FILEDATE,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["PRCTR"]', 'STRING') AS PRCTR,
		try_variant_get(JSONFIELD, '$["DATBI"]', 'STRING') AS DATBI,
		try_variant_get(JSONFIELD, '$["KOKRS"]', 'STRING') AS KOKRS,
		try_variant_get(JSONFIELD, '$["DATAB"]', 'STRING') AS DATAB,
		try_variant_get(JSONFIELD, '$["ERSDA"]', 'STRING') AS ERSDA,
		try_variant_get(JSONFIELD, '$["USNAM"]', 'STRING') AS USNAM,
		try_variant_get(JSONFIELD, '$["MERKMAL"]', 'STRING') AS MERKMAL,
		try_variant_get(JSONFIELD, '$["ABTEI"]', 'STRING') AS ABTEI,
		try_variant_get(JSONFIELD, '$["VERAK"]', 'STRING') AS VERAK,
		try_variant_get(JSONFIELD, '$["Verak_User"]', 'STRING') AS VERAK_USER, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["WAERS"]', 'STRING') AS WAERS,
		try_variant_get(JSONFIELD, '$["Nprctr"]', 'STRING') AS NPRCTR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Land1"]', 'STRING') AS LAND1, -- No Mapping in GMX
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
		try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS BUKRS,
		try_variant_get(JSONFIELD, '$["Vname"]', 'STRING') AS VNAME, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Recid"]', 'STRING') AS RECID, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Etype"]', 'STRING') AS ETYPE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Txjcd"]', 'STRING') AS TXJCD, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Regio"]', 'STRING') AS REGIO, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kvewe"]', 'STRING') AS KVEWE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kappl"]', 'STRING') AS KAPPL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kalsm"]', 'STRING') AS KALSM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Logsystem"]', 'STRING') AS LOGSYSTEM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["LOCK_IND"]', 'STRING') AS LOCK_IND,
		try_variant_get(JSONFIELD, '$["Pca_Template"]', 'STRING') AS PCA_TEMPLATE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Segment"]', 'STRING') AS SEGMENT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Eew_Cepc_Ps_Dummy"]', 'STRING') AS EEW_CEPC_PS_DUMMY, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE -- No Mapping in GMX
    from {{ source('SAPH','SAP_COM_EV_CEPC') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_COM_EV_CEPC'
        )
QUALIFY ROW_NUMBER() OVER ( PARTITION BY DATBI, KOKRS, PRCTR ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
),
transform_data as (
    SELECT
        _FILENAME AS _FILENAME,
        _FILEDATE AS _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		MANDT as MANDT,
		PRCTR as PRCTR,
		TO_CHAR(TO_DATE(DATBI), 'yyyyMMdd') AS DATBI,		
		KOKRS as KOKRS,
		TO_CHAR(TO_DATE(DATAB), 'yyyyMMdd') AS DATAB,
		TO_CHAR(TO_DATE(ERSDA), 'yyyyMMdd') AS ERSDA,
		USNAM as USNAM,
		MERKMAL as MERKMAL,
		ABTEI as ABTEI,
		VERAK as VERAK,
		VERAK_USER as VERAK_USER,
		WAERS as WAERS,
		NPRCTR as NPRCTR,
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
		BUKRS as BUKRS,
		VNAME as VNAME,
		RECID as RECID,
		ETYPE as ETYPE,
		TXJCD as TXJCD,
		REGIO as REGIO,
		KVEWE as KVEWE,
		KAPPL as KAPPL,
		KALSM as KALSM,
		LOGSYSTEM as LOGSYSTEM,
		LOCK_IND as LOCK_IND,
		PCA_TEMPLATE as PCA_TEMPLATE,
		SEGMENT as SEGMENT,
		EEW_CEPC_PS_DUMMY as EEW_CEPC_PS_DUMMY,
		UPDATE_DATE as UPDATE_DATE
    FROM source_data 
),

type_data as (
    SELECT
        _FILENAME,
        _FILEDATE,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		MANDT,
		PRCTR,
		DATBI,
		KOKRS,
		DATAB,
		ERSDA,
		USNAM,
		MERKMAL,
		ABTEI,
		VERAK,
		VERAK_USER,
		WAERS,
		NPRCTR,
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
		BUKRS,
		VNAME,
		RECID,
		ETYPE,
		TXJCD,
		REGIO,
		KVEWE,
		KAPPL,
		KALSM,
		LOGSYSTEM,
		LOCK_IND,
		PCA_TEMPLATE,
		SEGMENT,
		EEW_CEPC_PS_DUMMY,
		UPDATE_DATE
    FROM transform_data 
)

	select * from type_data