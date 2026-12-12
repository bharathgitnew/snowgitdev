/************
	Model file generated from SAPAPIUtility
	*************/

	{{ config(
		materialized='tel_incremental',
		incremental_strategy='merge',
		alias='SAPAPI_ZCDV_T_CMTU230_ZSDT2004',
		unique_key = ['SEQNO'],
		transient=false,
		tags = ['daily_3am']
) }}

	with source_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["SEQNO"]', 'STRING') AS `SEQNO`,
 	 	try_variant_get(JSONFIELD, '$["PRC_STS"]', 'STRING') AS `PRC_STS`,
 	 	try_variant_get(JSONFIELD, '$["AUFNR"]', 'STRING') AS `AUFNR`,
 	 	try_variant_get(JSONFIELD, '$["VORNR"]', 'STRING') AS `VORNR`,
 	 	try_variant_get(JSONFIELD, '$["BUDAT"]', 'STRING') AS `BUDAT`,
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`,
 	 	try_variant_get(JSONFIELD, '$["ZSEQUE"]', 'STRING') AS `ZSEQUE`,
 	 	try_variant_get(JSONFIELD, '$["ARBPL"]', 'STRING') AS `ARBPL`,
 	 	try_variant_get(JSONFIELD, '$["ZKUNNR"]', 'STRING') AS `ZKUNNR`,
 	 	try_variant_get(JSONFIELD, '$["ZACTBC"]', 'STRING') AS `ZACTBC`,
 	 	try_variant_get(JSONFIELD, '$["ZACTWH"]', 'STRING') AS `ZACTWH`,
 	 	try_variant_get(JSONFIELD, '$["C_DATE"]', 'STRING') AS `C_DATE`,
 	 	try_variant_get(JSONFIELD, '$["C_TIME"]', 'STRING') AS `C_TIME`,
 	 	try_variant_get(JSONFIELD, '$["C_USER"]', 'STRING') AS `C_USER`,
 	 	try_variant_get(JSONFIELD, '$["C_PGM"]', 'STRING') AS `C_PGM`,
 	 	try_variant_get(JSONFIELD, '$["U_DATE"]', 'STRING') AS `U_DATE`,
 	 	try_variant_get(JSONFIELD, '$["U_TIME"]', 'STRING') AS `U_TIME`,
 	 	try_variant_get(JSONFIELD, '$["U_USER"]', 'STRING') AS `U_USER`,
 	 	try_variant_get(JSONFIELD, '$["U_PGM"]', 'STRING') AS `U_PGM`,
    from {{ source('SAPH','SAP_SDT_EV_ZSDT2004_GMX') }}
	{% if is_tel_incremental() %}WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["SEQNO"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
	),

	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		LPAD(coalesce(`SEQNO`,'', 0),10,'0') as `SEQNO`,
		MANDT as MANDT,
		coalesce(`ARBPL`,'', 0) as `ARBPL`,
		coalesce(`AUFNR`,'', 0) as `AUFNR`,
		COALESCE(REGEXP_REPLACE(try_to_date(`BUDAT`),'-',''),'') as `BUDAT`,
		COALESCE(REGEXP_REPLACE(try_to_date(`C_DATE`),'-',''),'') as `C_DATE`,
		C_PGM as C_PGM,
		REGEXP_REPLACE(`C_TIME`,':') as `C_TIME`,
		C_USER as C_USER,
		PRC_STS as PRC_STS,
		COALESCE(REGEXP_REPLACE(try_to_date(`U_DATE`),'-',''),'') as `U_DATE`,
		U_PGM as U_PGM,
		REGEXP_REPLACE(`U_TIME`,':') as `U_TIME`,
		coalesce(`U_USER`,'', 0) as `U_USER`,
		LPAD(coalesce(`VORNR`,'', 0),4,'0') as `VORNR`,
		WERKS as WERKS,
		coalesce(`ZACTBC`,'', 0) as `ZACTBC`,
		coalesce(`ZACTWH`,'', 0) as `ZACTWH`,
		LPAD(coalesce(`ZKUNNR`,'', 0),6,'0') as `ZKUNNR`,
		coalesce(`ZSEQUE`,'', 0) as `ZSEQUE`
    FROM source_data
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        AUDIT_LOG_ID,
        _ROW_HASH,
		SEQNO,
		MANDT,
		ARBPL,
		AUFNR,
		BUDAT,
		C_DATE,
		C_PGM,
		C_TIME,
		C_USER,
		PRC_STS,
		U_DATE,
		U_PGM,
		U_TIME,
		U_USER,
		VORNR,
		WERKS,
		ZACTBC,
		ZACTWH,
		ZKUNNR,
		ZSEQUE
    FROM transform_data
)

	select * from type_data