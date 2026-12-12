/************
Model file generated from SAPAPIUtility
*************/


{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='SAPAPI_ZCDV_T_CMTU046_COBK',
    unique_key = ['KOKRS',
    'BELNR']
) }}

with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["KOKRS"]', 'STRING') AS KOKRS,
		try_variant_get(JSONFIELD, '$["BELNR"]', 'STRING') AS BELNR,
		try_variant_get(JSONFIELD, '$["GJAHR"]', 'STRING') AS GJAHR,
		try_variant_get(JSONFIELD, '$["VERSN"]', 'STRING') AS VERSN,
		try_variant_get(JSONFIELD, '$["VRGNG"]', 'STRING') AS VRGNG,
		try_variant_get(JSONFIELD, '$["TIMESTMP"]', 'STRING') AS TIMESTMP,
		try_variant_get(JSONFIELD, '$["PERAB"]', 'STRING') AS PERAB,
		try_variant_get(JSONFIELD, '$["PERBI"]', 'STRING') AS PERBI,
		try_variant_get(JSONFIELD, '$["BLDAT"]', 'STRING') AS BLDAT,
		try_variant_get(JSONFIELD, '$["BUDAT"]', 'STRING') AS BUDAT,
		try_variant_get(JSONFIELD, '$["CPUDT"]', 'STRING') AS CPUDT,
		try_variant_get(JSONFIELD, '$["USNAM"]', 'STRING') AS USNAM,
		try_variant_get(JSONFIELD, '$["BLTXT"]', 'STRING') AS BLTXT,
		try_variant_get(JSONFIELD, '$["STFLG"]', 'STRING') AS STFLG,
		try_variant_get(JSONFIELD, '$["STOKZ"]', 'STRING') AS STOKZ,
		try_variant_get(JSONFIELD, '$["REFBT"]', 'STRING') AS REFBT,
		try_variant_get(JSONFIELD, '$["REFBN"]', 'STRING') AS REFBN,
		try_variant_get(JSONFIELD, '$["REFBK"]', 'STRING') AS REFBK,
		try_variant_get(JSONFIELD, '$["REFGJ"]', 'STRING') AS REFGJ,
		try_variant_get(JSONFIELD, '$["BLART"]', 'STRING') AS BLART,
		try_variant_get(JSONFIELD, '$["Ldgrp"]', 'STRING') AS LDGRP, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["ORGVG"]', 'STRING') AS ORGVG,
		try_variant_get(JSONFIELD, '$["SUMBZ"]', 'STRING') AS SUMBZ,
		try_variant_get(JSONFIELD, '$["DELBZ"]', 'STRING') AS DELBZ,
		try_variant_get(JSONFIELD, '$["WSDAT"]', 'STRING') AS WSDAT,
		try_variant_get(JSONFIELD, '$["KURST"]', 'STRING') AS KURST,
		try_variant_get(JSONFIELD, '$["Varnr"]', 'STRING') AS VARNR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["KWAER"]', 'STRING') AS KWAER,
		try_variant_get(JSONFIELD, '$["Ctyp1"]', 'STRING') AS CTYP1, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Ctyp2"]', 'STRING') AS CTYP2, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Ctyp3"]', 'STRING') AS CTYP3, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Ctyp4"]', 'STRING') AS CTYP4, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["AWTYP"]', 'STRING') AS AWTYP,
		try_variant_get(JSONFIELD, '$["AWORG"]', 'STRING') AS AWORG,
		try_variant_get(JSONFIELD, '$["LOGSYSTEM"]', 'STRING') AS LOGSYSTEM,
		try_variant_get(JSONFIELD, '$["CPUTM"]', 'STRING') AS CPUTM,
		try_variant_get(JSONFIELD, '$["ALEBZ"]', 'STRING') AS ALEBZ,
		try_variant_get(JSONFIELD, '$["ALEBN"]', 'STRING') AS ALEBN,
		try_variant_get(JSONFIELD, '$["AWSYS"]', 'STRING') AS AWSYS,
		try_variant_get(JSONFIELD, '$["AWREF_REV"]', 'STRING') AS AWREF_REV,
		try_variant_get(JSONFIELD, '$["AWORG_REV"]', 'STRING') AS AWORG_REV,
		try_variant_get(JSONFIELD, '$["Awkey"]', 'STRING') AS AWKEY, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Valdt"]', 'STRING') AS VALDT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Kokrs_Sender"]', 'STRING') AS KOKRS_SENDER, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Belnr_Sender"]', 'STRING') AS BELNR_SENDER, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Logsystem_Sender"]', 'STRING') AS LOGSYSTEM_SENDER, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Reprocessing_Status_Code"]', 'STRING') AS REPROCESSING_STATUS_CODE -- No Mapping in GMX
    from {{ source('SAPH','SAP_US_COT_EV_COBK') }}
	{% if is_tel_incremental() %}WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01'){% endif %}
	QUALIFY (ROW_NUMBER() OVER (PARTITION BY KOKRS,BELNR ORDER BY  _FILEDATE DESC )) = 1

),

transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		MANDT as MANDT,
		KOKRS as KOKRS,
		BELNR as BELNR,
		GJAHR as GJAHR,
		VERSN as VERSN,
		VRGNG as VRGNG,
		TIMESTMP as TIMESTMP,
		PERAB as PERAB,
		PERBI as PERBI,
		BLDAT as BLDAT,
		BUDAT as BUDAT,
		CPUDT as CPUDT,
		USNAM as USNAM,
		BLTXT as BLTXT,
		STFLG as STFLG,
		STOKZ as STOKZ,
		REFBT as REFBT,
		REFBN as REFBN,
		REFBK as REFBK,
		REFGJ as REFGJ,
		BLART as BLART,
		LDGRP as LDGRP,
		ORGVG as ORGVG,
		SUMBZ as SUMBZ,
		DELBZ as DELBZ,
		WSDAT as WSDAT,
		KURST as KURST,
		VARNR as VARNR,
		KWAER as KWAER,
		CTYP1 as CTYP1,
		CTYP2 as CTYP2,
		CTYP3 as CTYP3,
		CTYP4 as CTYP4,
		AWTYP as AWTYP,
		AWORG as AWORG,
		LOGSYSTEM as LOGSYSTEM,
		CPUTM as CPUTM,
		ALEBZ as ALEBZ,
		ALEBN as ALEBN,
		AWSYS as AWSYS,
		AWREF_REV as AWREF_REV,
		AWORG_REV as AWORG_REV,
		AWKEY as AWKEY,
		VALDT as VALDT,
		KOKRS_SENDER as KOKRS_SENDER,
		BELNR_SENDER as BELNR_SENDER,
		LOGSYSTEM_SENDER as LOGSYSTEM_SENDER,
		REPROCESSING_STATUS_CODE as REPROCESSING_STATUS_CODE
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
		BELNR,
		GJAHR,
		VERSN,
		VRGNG,
		TIMESTMP,
		PERAB,
		PERBI,
		BLDAT,
		BUDAT,
		CPUDT,
		USNAM,
		BLTXT,
		STFLG,
		STOKZ,
		REFBT,
		REFBN,
		REFBK,
		REFGJ,
		BLART,
		LDGRP,
		ORGVG,
		SUMBZ,
		DELBZ,
		WSDAT,
		KURST,
		VARNR,
		KWAER,
		CTYP1,
		CTYP2,
		CTYP3,
		CTYP4,
		AWTYP,
		AWORG,
		LOGSYSTEM,
		CPUTM,
		ALEBZ,
		ALEBN,
		AWSYS,
		AWREF_REV,
		AWORG_REV,
		AWKEY,
		VALDT,
		KOKRS_SENDER,
		BELNR_SENDER,
		LOGSYSTEM_SENDER,
		REPROCESSING_STATUS_CODE
    FROM transform_data 
)

	select * from type_data