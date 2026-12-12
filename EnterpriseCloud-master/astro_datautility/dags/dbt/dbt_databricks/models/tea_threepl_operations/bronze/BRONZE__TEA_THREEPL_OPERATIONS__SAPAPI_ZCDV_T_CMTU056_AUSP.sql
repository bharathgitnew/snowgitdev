{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='merge',
    	  alias='SAPAPI_ZCDV_T_CMTU056_AUSP',
    	  unique_key = ['OBJEK','ATINN','ATZHL','MAFID','KLART','ADZHL'],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILENAME,
        _FILEDATE,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT, -- No Mapping in GMX
		LPAD(coalesce(try_variant_get(JSONFIELD, '$["OBJEK"]', 'STRING'),'', 0),18,'0') as `OBJEK`,
		try_variant_get(JSONFIELD, '$["ATINN"]', 'STRING') AS ATINN,
		LPAD(coalesce(try_variant_get(JSONFIELD, '$["ATZHL"]', 'STRING'),'', 0),3,'0') as `ATZHL`,
		try_variant_get(JSONFIELD, '$["MAFID"]', 'STRING') AS MAFID,
		LPAD(coalesce(try_variant_get(JSONFIELD, '$["KLART"]', 'STRING'),'', 0),3,'0') as `KLART`,
		LPAD(coalesce(try_variant_get(JSONFIELD, '$["ADZHL"]', 'STRING'),'', 0),4,'0') as `ADZHL`,
		try_variant_get(JSONFIELD, '$["ATWRT"]', 'STRING') AS ATWRT,
		try_variant_get(JSONFIELD, '$["ATFLV"]', 'STRING') AS ATFLV,
		try_variant_get(JSONFIELD, '$["ATAWE"]', 'STRING') AS ATAWE,
		try_variant_get(JSONFIELD, '$["ATFLB"]', 'STRING') AS ATFLB,
		try_variant_get(JSONFIELD, '$["ATAW1"]', 'STRING') AS ATAW1,
		try_variant_get(JSONFIELD, '$["ATCOD"]', 'STRING') AS ATCOD,
		try_variant_get(JSONFIELD, '$["ATTLV"]', 'STRING') AS ATTLV,
		try_variant_get(JSONFIELD, '$["ATTLB"]', 'STRING') AS ATTLB,
		try_variant_get(JSONFIELD, '$["ATPRZ"]', 'STRING') AS ATPRZ,
		try_variant_get(JSONFIELD, '$["ATINC"]', 'STRING') AS ATINC,
		try_variant_get(JSONFIELD, '$["ATAUT"]', 'STRING') AS ATAUT,
		try_variant_get(JSONFIELD, '$["AENNR"]', 'STRING') AS AENNR,
		try_variant_get(JSONFIELD, '$["DATUV"]', 'STRING') AS DATUV,
		try_variant_get(JSONFIELD, '$["LKENZ"]', 'STRING') AS LKENZ,
		try_variant_get(JSONFIELD, '$["ATIMB"]', 'STRING') AS ATIMB,
		try_variant_get(JSONFIELD, '$["ATZIS"]', 'STRING') AS ATZIS,
		try_variant_get(JSONFIELD, '$["ATSRT"]', 'STRING') AS ATSRT,
		try_variant_get(JSONFIELD, '$["ATVGLART"]', 'STRING') AS ATVGLART,
		try_variant_get(JSONFIELD, '$["DATUB"]', 'STRING') AS DATUB,
		try_variant_get(JSONFIELD, '$["Dec_Value_From"]', 'STRING') AS DEC_VALUE_FROM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Dec_Value_To"]', 'STRING') AS DEC_VALUE_TO, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Curr_Value_From"]', 'STRING') AS CURR_VALUE_FROM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Curr_Value_To"]', 'STRING') AS CURR_VALUE_TO, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Currency"]', 'STRING') AS CURRENCY, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Date_From"]', 'STRING') AS DATE_FROM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Date_To"]', 'STRING') AS DATE_TO, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Time_From"]', 'STRING') AS TIME_FROM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Time_To"]', 'STRING') AS TIME_TO, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE -- No Mapping in GMX
   	FROM {{ source('SAPH','SAP_QMT_EV_AUSP') }}
	{% if is_tel_incremental() %}
		WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01')
	{% endif %}
        QUALIFY (ROW_NUMBER() OVER (
			PARTITION BY 
				OBJEK,
				ATINN,
				ATZHL,
				MAFID,
				KLART,
				ADZHL 
			ORDER BY  _FILEDATE DESC )) = 1
	),
	transform_data as (
    SELECT
        _FILENAME AS _FILENAME,
        _FILEDATE AS _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		MANDT as MANDT,
		LPAD(coalesce(`OBJEK`,'', 0),18,'0') as `OBJEK`,
		CASE 
        	WHEN ATINN = 'ZMM_PO_EKORG' THEN '0000000001'
			WHEN ATINN = 'ZMM_PO_TYPE' THEN '0000000003'
			WHEN ATINN = 'ZMM_PO_PRICE' THEN '0000000004'
			WHEN ATINN = 'ZMM_PO_PRICE_JPY' THEN '0000000005'
			WHEN ATINN = 'Z_PONUMBER' THEN '0000000006'
			WHEN ATINN = 'Z_GRDATE' THEN '0000000007'
			WHEN ATINN = 'DUMMY' THEN '0000000008'
			WHEN ATINN = 'Z_STOCK_SDATE' THEN '0000000010'
			WHEN ATINN = 'Z_STOCK_STIME' THEN '0000000011'
			WHEN ATINN = 'Z_STOCK_CHARG' THEN '0000000012'
			WHEN ATINN = 'Z_STOCK_SERIAL' THEN '0000000013'
			WHEN ATINN = 'Z_STOCK_BBDATE' THEN '0000000014'
			WHEN ATINN = 'Z_STOCK_FCBATCH' THEN '0000000015'
			WHEN ATINN = 'Z_STOCK_INITPLT' THEN '0000000016'
			WHEN ATINN = 'Z_STOCK_PREPLT' THEN '0000000017'
			WHEN ATINN = 'LOBM_LWEDT' THEN '9999999437'
			ELSE NULL
    	END AS ATINN,
		LPAD(coalesce(`ATZHL`,'', 0),3,'0') as `ATZHL`,
		MAFID as MAFID,
		LPAD(coalesce(`KLART`,'', 0),3,'0') as `KLART`,
		LPAD(coalesce(`ADZHL`,'', 0),4,'0') as `ADZHL`,
		coalesce(`ATWRT`,'', 0) as `ATWRT`,
		ATFLV as ATFLV,
		coalesce(`ATAWE`,'', 0) as `ATAWE`,
		ATFLB as ATFLB,
		coalesce(`ATAW1`,'', 0) as `ATAW1`,
		ATCOD as ATCOD,
		ATTLV as ATTLV,
		ATTLB as ATTLB,
		coalesce(`ATPRZ`,'', 0) as `ATPRZ`,
		ATINC as ATINC,
		coalesce(`ATAUT`,'', 0) as `ATAUT`,
		coalesce(`AENNR`,'', 0) as `AENNR`,
		LPAD(coalesce(`DATUV`,'', 0),8,'0') as `DATUV`,
		Case when `LKENZ`='X' then 'true' else 'false' end as `LKENZ`,
		LPAD(coalesce(`ATIMB`,'', 0),30,'0') as `ATIMB`,
		LPAD(coalesce(`ATZIS`,'', 0),3,'0') as `ATZIS`,
		LPAD(coalesce(`ATSRT`,'', 0),4,'0') as `ATSRT`,
		coalesce(`ATVGLART`,'', 0) as `ATVGLART`,
		COALESCE(TO_CHAR(TO_TIMESTAMP(DATUB, 'YYYY-MM-DD HH24:MI:SS.FF7'), 'yyyyMMdd'), '00000000') AS DATUB ,
		DEC_VALUE_FROM as DEC_VALUE_FROM,
		DEC_VALUE_TO as DEC_VALUE_TO,
		CURR_VALUE_FROM as CURR_VALUE_FROM,
		CURR_VALUE_TO as CURR_VALUE_TO,
		CURRENCY as CURRENCY,
		DATE_FROM as DATE_FROM,
		DATE_TO as DATE_TO,
		TIME_FROM as TIME_FROM,
		TIME_TO as TIME_TO,
		UPDATE_DATE as UPDATE_DATE
    FROM source_data 
),
type_data as (
    SELECT
		CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        CAST(_AUDIT_LOG_ID as VARCHAR(128)) as _AUDIT_LOG_ID,
        CAST(_ROW_HASH as VARCHAR(128)) as _ROW_HASH,
		MANDT,
		OBJEK,
		ATINN,
		ATZHL,
		MAFID,
		KLART,
		ADZHL,
		ATWRT,
		ATFLV,
		ATAWE,
		ATFLB,
		ATAW1,
		ATCOD,
		ATTLV,
		ATTLB,
		ATPRZ,
		ATINC,
		ATAUT,
		AENNR,
		DATUV,
		LKENZ,
		ATIMB,
		ATZIS,
		ATSRT,
		ATVGLART,
		DATUB,
		DEC_VALUE_FROM,
		DEC_VALUE_TO,
		CURR_VALUE_FROM,
		CURR_VALUE_TO,
		CURRENCY,
		DATE_FROM,
		DATE_TO,
		TIME_FROM,
		TIME_TO,
		UPDATE_DATE
    FROM transform_data 
)

	select * from type_data