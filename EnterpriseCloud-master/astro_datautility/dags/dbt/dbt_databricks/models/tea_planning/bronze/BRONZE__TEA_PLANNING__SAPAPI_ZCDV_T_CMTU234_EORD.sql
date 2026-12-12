/************
	Model file generated from SAPAPIUtility
	*************/


	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='merge',
    	  alias='SAPAPI_ZCDV_T_CMTU234_EORD',
    	  unique_key = ['MATNR',
    'WERKS',
    'ZEORD'],
    	  transient=false
) }}

	with source_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS `MATNR`,
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`,
 	 	try_variant_get(JSONFIELD, '$["ZEORD"]', 'STRING') AS `ZEORD`,
 	 	try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS `ERDAT`,
 	 	try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS `ERNAM`,
 	 	try_variant_get(JSONFIELD, '$["VDATU"]', 'STRING') AS `VDATU`,
 	 	try_variant_get(JSONFIELD, '$["BDATU"]', 'STRING') AS `BDATU`,
 	 	try_variant_get(JSONFIELD, '$["LIFNR"]', 'STRING') AS `LIFNR`,
 	 	try_variant_get(JSONFIELD, '$["FLIFN"]', 'STRING') AS `FLIFN`,
 	 	try_variant_get(JSONFIELD, '$["EBELN"]', 'STRING') AS `EBELN`,
 	 	try_variant_get(JSONFIELD, '$["EBELP"]', 'STRING') AS `EBELP`,
 	 	try_variant_get(JSONFIELD, '$["FEBEL"]', 'STRING') AS `FEBEL`,
 	 	try_variant_get(JSONFIELD, '$["RESWK"]', 'STRING') AS `RESWK`,
 	 	try_variant_get(JSONFIELD, '$["FRESW"]', 'STRING') AS `FRESW`,
 	 	try_variant_get(JSONFIELD, '$["EMATN"]', 'STRING') AS `EMATN`,
 	 	try_variant_get(JSONFIELD, '$["NOTKZ"]', 'STRING') AS `NOTKZ`,
 	 	try_variant_get(JSONFIELD, '$["EKORG"]', 'STRING') AS `EKORG`,
 	 	try_variant_get(JSONFIELD, '$["VRTYP"]', 'STRING') AS `VRTYP`,
 	 	try_variant_get(JSONFIELD, '$["EORTP"]', 'STRING') AS `EORTP`,
 	 	try_variant_get(JSONFIELD, '$["AUTET"]', 'STRING') AS `AUTET`,
 	 	try_variant_get(JSONFIELD, '$["MEINS"]', 'STRING') AS `MEINS`,
 	 	try_variant_get(JSONFIELD, '$["LOGSY"]', 'STRING') AS `LOGSY`,
 	 	try_variant_get(JSONFIELD, '$["SOBKZ"]', 'STRING') AS `SOBKZ`,
 	 	try_variant_get(JSONFIELD, '$["LASTCHANGEDATETIME"]', 'STRING') AS `LASTCHANGEDATETIME`,
		try_variant_get(JSONFIELD, '$["SRM_CONTRACT_ID"]', 'STRING') AS SRM_CONTRACT_ID,
		try_variant_get(JSONFIELD, '$["SRM_CONTRACT_ITM"]', 'STRING') AS SRM_CONTRACT_ITM,
		try_variant_get(JSONFIELD, '$["DUMMY_EORD_INCL_EEW_PS"]', 'STRING') AS DUMMY_EORD_INCL_EEW_PS,
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE,
		try_variant_get(JSONFIELD, '$["update_time"]', 'STRING') AS UPDATE_TIME
	from {{ source('SAPH','SAP_MMM_EV_EORD') }}
	{% if is_tel_incremental() %}WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY MATNR,WERKS,ZEORD  ORDER BY  _FILEDATE DESC )) = 1

	),

	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		MATNR as MATNR,
		WERKS as WERKS,
 	 	LPAD(`ZEORD`,5,'0') AS `ZEORD`,
		MANDT as MANDT,
 	 	COALESCE(`AUTET`,'') AS `AUTET`,
 	 	REGEXP_REPLACE(try_to_date(`BDATU`),'-','') AS `BDATU`,
		DUMMY_EORD_INCL_EEW_PS as DUMMY_EORD_INCL_EEW_PS,
 	 	COALESCE(`EBELN`,'') AS `EBELN`,
 	 	LPAD(`EBELP`,5,'0') AS `EBELP`,
		EKORG as EKORG,
 	 	COALESCE(`EMATN`,'') AS `EMATN`,
		EORTP as EORTP,
		COALESCE(REGEXP_REPLACE(try_to_date(`ERDAT`),'-',''),'') as `ERDAT`,
		ERNAM as ERNAM,
 	 	CASE WHEN `FEBEL`='X' THEN 'true' ELSE 'false' END AS `FEBEL`,
 	 	CASE WHEN `FLIFN`='X' THEN 'true' ELSE 'false' END AS `FLIFN`,
 	 	CASE WHEN `FRESW`='X' THEN 'true' ELSE 'false' END AS `FRESW`,
		LASTCHANGEDATETIME as LASTCHANGEDATETIME,
		LIFNR as LIFNR,
 	 	COALESCE(`LOGSY`,'') AS `LOGSY`,
 	 	COALESCE(`MEINS`,'') AS `MEINS`,
 	 	CASE WHEN `NOTKZ`='X' THEN 'true' ELSE 'false' END AS `NOTKZ`,
 	 	COALESCE(`RESWK`,'') AS `RESWK`,
 	 	COALESCE(`SOBKZ`,'') AS `SOBKZ`,
		SRM_CONTRACT_ID as SRM_CONTRACT_ID,
		SRM_CONTRACT_ITM as SRM_CONTRACT_ITM,
		COALESCE(REGEXP_REPLACE(TO_DATE(`VDATU`),'-',''),'') as `VDATU`,
 	 	COALESCE(`VRTYP`,'') AS `VRTYP`,
		UPDATE_TIME as UPDATE_TIME,
		UPDATE_DATE as UPDATE_DATE
    FROM source_data
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		MATNR,
		WERKS,
		ZEORD,
		MANDT,
		AUTET,
		BDATU,
		DUMMY_EORD_INCL_EEW_PS,
		EBELN,
		EBELP,
		EKORG,
		EMATN,
		EORTP,
		ERDAT,
		ERNAM,
		FEBEL,
		FLIFN,
		FRESW,
		LASTCHANGEDATETIME,
		LIFNR,
		LOGSY,
		MEINS,
		NOTKZ,
		RESWK,
		SOBKZ,
		SRM_CONTRACT_ID,
		SRM_CONTRACT_ITM,
		VDATU,
		VRTYP,
		UPDATE_TIME,
		UPDATE_DATE
    FROM transform_data
)

	select * from type_data