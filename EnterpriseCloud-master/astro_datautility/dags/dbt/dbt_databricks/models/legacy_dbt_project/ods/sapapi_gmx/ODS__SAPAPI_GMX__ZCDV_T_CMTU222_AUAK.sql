{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='ZCDV_T_CMTU222_AUAK',
    	  unique_key = ['BELNR'],
    	  tags=["finance_gmx"],
    	  transient=false	
) }} 

with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["BELNR"]', 'STRING') AS BELNR,
		try_variant_get(JSONFIELD, '$["KOKRS"]', 'STRING') AS KOKRS,
		try_variant_get(JSONFIELD, '$["BUDAT"]', 'STRING') AS BUDAT,
		try_variant_get(JSONFIELD, '$["BZDAT"]', 'STRING') AS BZDAT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["CPUDT"]', 'STRING') AS CPUDT,
		try_variant_get(JSONFIELD, '$["WSDAT"]', 'STRING') AS WSDAT,
		try_variant_get(JSONFIELD, '$["KURST"]', 'STRING') AS KURST,
		try_variant_get(JSONFIELD, '$["GJAHR"]', 'STRING') AS GJAHR,
		try_variant_get(JSONFIELD, '$["PERIO"]', 'STRING') AS PERIO,
		try_variant_get(JSONFIELD, '$["PERBZ"]', 'STRING') AS PERBZ, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["OBJNR"]', 'STRING') AS OBJNR,
		try_variant_get(JSONFIELD, '$["STFLG"]', 'STRING') AS STFLG, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["STBEL"]', 'STRING') AS STBEL, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["STOKZ"]', 'STRING') AS STOKZ, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["ABSCH"]', 'STRING') AS ABSCH, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["URSCH"]', 'STRING') AS URSCH, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["GMENG"]', 'STRING') AS GMENG, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["GEINH"]', 'STRING') AS GEINH, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["ANALG"]', 'STRING') AS ANALG, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["ABRNR"]', 'STRING') AS ABRNR,
		try_variant_get(JSONFIELD, '$["KSTAR"]', 'STRING') AS KSTAR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["ERSCH"]', 'STRING') AS ERSCH, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["SAPRL"]', 'STRING') AS SAPRL,
		try_variant_get(JSONFIELD, '$["AWSYS"]', 'STRING') AS AWSYS, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["CO_VAART"]', 'STRING') AS CO_VAART,
		try_variant_get(JSONFIELD, '$["BUPERIO"]', 'STRING') AS BUPERIO,
		try_variant_get(JSONFIELD, '$["BUGJAHR"]', 'STRING') AS BUGJAHR,
		try_variant_get(JSONFIELD, '$["TIMESTMP"]', 'STRING') AS TIMESTMP,
		try_variant_get(JSONFIELD, '$["PERIO_F"]', 'STRING') AS PERIO_F, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["PERIO_T"]', 'STRING') AS PERIO_T, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["VERSN"]', 'STRING') AS VERSN,
		try_variant_get(JSONFIELD, '$["WRTTP"]', 'STRING') AS WRTTP,
		try_variant_get(JSONFIELD, '$["BLDAT"]', 'STRING') AS BLDAT,
		try_variant_get(JSONFIELD, '$["ADDCURR"]', 'STRING') AS ADDCURR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["LDGRP"]', 'STRING') AS LDGRP, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS BUKRS, 
		try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS DELFLAG, 
		try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS PSL_INSDATE, 
		try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS PSL_UPDDATE
    FROM {{ source('SAPH','SAP_US_PPT_EV_AUAK') }}
	{% if is_incremental() %} WHERE _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}), '1970-01-01') {% endif %}
	QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["BELNR"]', 'STRING') ORDER BY _FILENAME DESC,_FILEDATE DESC )) = 1
),
	
	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') AS _ROW_HASH,
		MANDT as MANDT,
		BELNR as BELNR,
		KOKRS as KOKRS,
		COALESCE(REGEXP_REPLACE(try_to_date(BUDAT),'-',''),'') as BUDAT,
		BZDAT as BZDAT,
		COALESCE(REGEXP_REPLACE(try_to_date(CPUDT),'-',''),'') as CPUDT,
		COALESCE(REGEXP_REPLACE(try_to_date(WSDAT),'-',''),'') as WSDAT,
		KURST as KURST,
		GJAHR as GJAHR,
		coalesce(LPAD(PERIO,3,'0'),'', 0) as PERIO,
		PERBZ as PERBZ,
		OBJNR as OBJNR,
		STFLG as STFLG,
		STBEL as STBEL,
		STOKZ as STOKZ,
		ABSCH as ABSCH,
		URSCH as URSCH,
		GMENG as GMENG,
		GEINH as GEINH,
		ANALG as ANALG,
		ABRNR as ABRNR,
		KSTAR as KSTAR,
		ERSCH as ERSCH,
		SAPRL as SAPRL,
		AWSYS as AWSYS,
		CO_VAART as CO_VAART,
		coalesce(LPAD(BUPERIO,3,'0'),'', 0) as BUPERIO,
		BUGJAHR as BUGJAHR,
		TIMESTMP as TIMESTMP,
		PERIO_F as PERIO_F,
		PERIO_T as PERIO_T,
		VERSN as VERSN,
		WRTTP as WRTTP,
		COALESCE(REGEXP_REPLACE(try_to_date(BLDAT),'-',''),'') as BLDAT,
		ADDCURR as ADDCURR,
		LDGRP as LDGRP,
		BUKRS as BUKRS
    FROM source_data 
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		MANDT,
		BELNR,
		PERIO,
		PERBZ,
		OBJNR,
		STFLG,
		STBEL,
		STOKZ,
		ABSCH,
		URSCH,
		GMENG,
		GEINH,
		ANALG,
		ABRNR,
		KSTAR,
		ERSCH,
		SAPRL,
		AWSYS,
		CO_VAART,
		BUPERIO,
		BUGJAHR,
		TIMESTMP,
		KOKRS,
		PERIO_F,
		PERIO_T,
		VERSN,
		WRTTP,
		BLDAT,
		ADDCURR,
		LDGRP,
		BUDAT,
		BZDAT,
		CPUDT,
		WSDAT,
		KURST,
		GJAHR,
		BUKRS
    FROM transform_data 
)

select * from type_data