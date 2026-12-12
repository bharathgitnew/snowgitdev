{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='merge',
    	  alias='SAPAPI_ZCDV_T_CMTU074_EINA',
    	  unique_key = ['INFNR'],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["INFNR"]', 'STRING') AS INFNR,
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS MATNR,
		try_variant_get(JSONFIELD, '$["MATKL"]', 'STRING') AS MATKL,
		try_variant_get(JSONFIELD, '$["LIFNR"]', 'STRING') AS LIFNR,
		try_variant_get(JSONFIELD, '$["LOEKZ"]', 'STRING') AS LOEKZ,
		try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS ERDAT,
		try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS ERNAM,
		try_variant_get(JSONFIELD, '$["TXZ01"]', 'STRING') AS TXZ01,
		try_variant_get(JSONFIELD, '$["SORTL"]', 'STRING') AS SORTL,
		try_variant_get(JSONFIELD, '$["MEINS"]', 'STRING') AS MEINS,
		try_variant_get(JSONFIELD, '$["UMREZ"]', 'STRING') AS UMREZ,
		try_variant_get(JSONFIELD, '$["UMREN"]', 'STRING') AS UMREN,
		try_variant_get(JSONFIELD, '$["IDNLF"]', 'STRING') AS IDNLF,
		try_variant_get(JSONFIELD, '$["Verkf"]', 'STRING') AS VERKF, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Telf1"]', 'STRING') AS TELF1, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["MAHN1"]', 'STRING') AS MAHN1,
		try_variant_get(JSONFIELD, '$["MAHN2"]', 'STRING') AS MAHN2,
		try_variant_get(JSONFIELD, '$["MAHN3"]', 'STRING') AS MAHN3,
		try_variant_get(JSONFIELD, '$["URZNR"]', 'STRING') AS URZNR,
		try_variant_get(JSONFIELD, '$["URZDT"]', 'STRING') AS URZDT,
		try_variant_get(JSONFIELD, '$["URZLA"]', 'STRING') AS URZLA,
		try_variant_get(JSONFIELD, '$["URZTP"]', 'STRING') AS URZTP,
		try_variant_get(JSONFIELD, '$["URZZT"]', 'STRING') AS URZZT,
		try_variant_get(JSONFIELD, '$["LMEIN"]', 'STRING') AS LMEIN,
		try_variant_get(JSONFIELD, '$["REGIO"]', 'STRING') AS REGIO,
		try_variant_get(JSONFIELD, '$["VABME"]', 'STRING') AS VABME,
		try_variant_get(JSONFIELD, '$["LTSNR"]', 'STRING') AS LTSNR,
		try_variant_get(JSONFIELD, '$["LTSSF"]', 'STRING') AS LTSSF,
		try_variant_get(JSONFIELD, '$["WGLIF"]', 'STRING') AS WGLIF,
		try_variant_get(JSONFIELD, '$["RUECK"]', 'STRING') AS RUECK,
		try_variant_get(JSONFIELD, '$["LIFAB"]', 'STRING') AS LIFAB,
		try_variant_get(JSONFIELD, '$["LIFBI"]', 'STRING') AS LIFBI,
		try_variant_get(JSONFIELD, '$["KOLIF"]', 'STRING') AS KOLIF,
		try_variant_get(JSONFIELD, '$["ANZPU"]', 'STRING') AS ANZPU,
		try_variant_get(JSONFIELD, '$["PUNEI"]', 'STRING') AS PUNEI,
		try_variant_get(JSONFIELD, '$["RELIF"]', 'STRING') AS RELIF,
		try_variant_get(JSONFIELD, '$["MFRNR"]', 'STRING') AS MFRNR,
		try_variant_get(JSONFIELD, '$["DummyEinaInclEewPs"]', 'STRING') AS DUMMYEINAINCLEEWPS, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Lastchangedatetime"]', 'STRING') AS LASTCHANGEDATETIME, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Iseopblocked"]', 'STRING') AS ISEOPBLOCKED, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE -- No Mapping in GMX
	from {{ source('SAPH','SAP_MMM_EV_EINA') }}
	{% if is_tel_incremental() %}
		WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01')
	{% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY INFNR  ORDER BY  _FILEDATE DESC )) = 1
	),
	
	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		INFNR as INFNR,
		COALESCE(`MATNR`,'') as `MATNR`,
		COALESCE(`MATKL`,'') as `MATKL`,
		LIFNR as LIFNR,
		Case when `LOEKZ`='X' then 'true' else 'false' end as `LOEKZ`,
		COALESCE(REGEXP_REPLACE(try_to_date(`ERDAT`),'-',''),'') as `ERDAT`,
		ERNAM as ERNAM,
		COALESCE(`TXZ01`,'') as `TXZ01`,
		COALESCE(`SORTL`,'') as `SORTL`,
		MEINS as MEINS,
		UMREZ as UMREZ,
		UMREN as UMREN,
		COALESCE(`IDNLF`,'') as `IDNLF`,
		VERKF as VERKF,
		TELF1 as TELF1,
		MAHN1 as MAHN1,
		MAHN2 as MAHN2,
		MAHN3 as MAHN3,
		COALESCE(`URZNR`,'') as `URZNR`,
		COALESCE(REGEXP_REPLACE(try_to_date(`URZDT`::STRING),'-',''),'00000000') as `URZDT`,
		COALESCE(`URZLA`,'') as `URZLA`,
		COALESCE(`URZTP`,'') as `URZTP`,
		COALESCE(`URZZT`,'') as `URZZT`,
		COALESCE(`LMEIN`,'') as `LMEIN`,
		COALESCE(`REGIO`,'') as `REGIO`,
		COALESCE(`VABME`,'') as `VABME`,
		COALESCE(`LTSNR`,'') as `LTSNR`,
		LPAD(COALESCE(`LTSSF`,''),5,'0') as `LTSSF`,
		COALESCE(`WGLIF`,'') as `WGLIF`,
		COALESCE(`RUECK`,'') as `RUECK`,
		COALESCE(REGEXP_REPLACE(try_to_date(`LIFAB`::STRING),'-',''),'00000000') as `LIFAB`,
		COALESCE(REGEXP_REPLACE(try_to_date(`LIFBI`::STRING),'-',''),'00000000') as `LIFBI`,
		COALESCE(`KOLIF`,'') as `KOLIF`,
		ANZPU as ANZPU,
		COALESCE(`PUNEI`,'') as `PUNEI`,
		Case when `RELIF`='X' then 'true' else 'false' end as `RELIF`,
		COALESCE(`MFRNR`,'') as `MFRNR`,
		DUMMYEINAINCLEEWPS as DUMMYEINAINCLEEWPS,
		LASTCHANGEDATETIME as LASTCHANGEDATETIME,
		ISEOPBLOCKED as ISEOPBLOCKED,
		UPDATE_DATE as UPDATE_DATE
    FROM source_data 
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        AUDIT_LOG_ID,
        _ROW_HASH,
		INFNR,
		MATNR,
		MATKL,
		LIFNR,
		LOEKZ,
		ERDAT,
		ERNAM,
		TXZ01,
		SORTL,
		MEINS,
		UMREZ,
		UMREN,
		IDNLF,
		VERKF,
		TELF1,
		MAHN1,
		MAHN2,
		MAHN3,
		URZNR,
		URZDT,
		URZLA,
		URZTP,
		URZZT,
		LMEIN,
		REGIO,
		VABME,
		LTSNR,
		LTSSF,
		WGLIF,
		RUECK,
		LIFAB,
		LIFBI,
		KOLIF,
		ANZPU,
		PUNEI,
		RELIF,
		MFRNR,
		DUMMYEINAINCLEEWPS,
		LASTCHANGEDATETIME,
		ISEOPBLOCKED,
		UPDATE_DATE
    FROM transform_data 
)

	select * from type_data

