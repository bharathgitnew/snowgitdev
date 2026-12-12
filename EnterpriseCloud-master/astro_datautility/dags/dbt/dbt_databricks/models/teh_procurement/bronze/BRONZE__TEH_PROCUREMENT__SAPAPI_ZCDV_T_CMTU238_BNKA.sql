/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPAPI_ZCDV_T_CMTU238_BNKA',
    	  unique_key = [],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["BANKS"]', 'STRING') AS BANKS,
		try_variant_get(JSONFIELD, '$["BANKL"]', 'STRING') AS BANKL,
		try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS ERDAT,
		try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS ERNAM,
		try_variant_get(JSONFIELD, '$["BANKA"]', 'STRING') AS BANKA,
		try_variant_get(JSONFIELD, '$["PROVZ"]', 'STRING') AS PROVZ,
		try_variant_get(JSONFIELD, '$["STRAS"]', 'STRING') AS STRAS,
		try_variant_get(JSONFIELD, '$["ORT01"]', 'STRING') AS ORT01,
		try_variant_get(JSONFIELD, '$["SWIFT"]', 'STRING') AS SWIFT,
		try_variant_get(JSONFIELD, '$["BGRUP"]', 'STRING') AS BGRUP,
		try_variant_get(JSONFIELD, '$["XPGRO"]', 'STRING') AS XPGRO,
		try_variant_get(JSONFIELD, '$["LOEVM"]', 'STRING') AS LOEVM,
		try_variant_get(JSONFIELD, '$["BNKLZ"]', 'STRING') AS BNKLZ,
		try_variant_get(JSONFIELD, '$["PSKTO"]', 'STRING') AS PSKTO,
		try_variant_get(JSONFIELD, '$["ADRNR"]', 'STRING') AS ADRNR,
		try_variant_get(JSONFIELD, '$["BRNCH"]', 'STRING') AS BRNCH,
		try_variant_get(JSONFIELD, '$["CHKME"]', 'STRING') AS CHKME,
		try_variant_get(JSONFIELD, '$["VERS"]', 'STRING') AS VERS,
		try_variant_get(JSONFIELD, '$["IBAN_RULE"]', 'STRING') AS IBAN_RULE,
		try_variant_get(JSONFIELD, '$["SDD_B2B"]', 'STRING') AS SDD_B2B,
		try_variant_get(JSONFIELD, '$["SDD_COR1"]', 'STRING') AS SDD_COR1,
		try_variant_get(JSONFIELD, '$["SDD_RTRANS"]', 'STRING') AS SDD_RTRANS,
		try_variant_get(JSONFIELD, '$["ZNOCHECK"]', 'STRING') AS ZNOCHECK,
		try_variant_get(JSONFIELD, '$["ZACC_LEN"]', 'STRING') AS ZACC_LEN,
		try_variant_get(JSONFIELD, '$["ZRES1"]', 'STRING') AS ZRES1,
		try_variant_get(JSONFIELD, '$["ZRES2"]', 'STRING') AS ZRES2,
		try_variant_get(JSONFIELD, '$["ZRES3"]', 'STRING') AS ZRES3,
		try_variant_get(JSONFIELD, '$["ZRES4"]', 'STRING') AS ZRES4,
		try_variant_get(JSONFIELD, '$["ZRES5"]', 'STRING') AS ZRES5,
		try_variant_get(JSONFIELD, '$["ZRES6"]', 'STRING') AS ZRES6,
		try_variant_get(JSONFIELD, '$["ZRES7"]', 'STRING') AS ZRES7,
		try_variant_get(JSONFIELD, '$["ZRES8"]', 'STRING') AS ZRES8,
		try_variant_get(JSONFIELD, '$["ZRES9"]', 'STRING') AS ZRES9,
		try_variant_get(JSONFIELD, '$["ZRES10"]', 'STRING') AS ZRES10,
		try_variant_get(JSONFIELD, '$["BICKY"]', 'STRING') AS BICKY,
		try_variant_get(JSONFIELD, '$["RCCODE"]', 'STRING') AS RCCODE,
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE,
		try_variant_get(JSONFIELD, '$["update_time"]', 'STRING') AS UPDATE_TIME
	from {{ source('SAPH','SAP_FIM_EV_BNKA') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_FIM_EV_BNKA'
        )	
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY BANKL, BANKS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		BANKL as BANKL,
		BANKS as BANKS,
		MANDT as MANDT,
		coalesce(ADRNR,'', 0) as ADRNR,
		BANKA as BANKA,
		coalesce(BGRUP,'', 0) as BGRUP,
		coalesce(BICKY,'', 0) as BICKY,
		coalesce(BNKLZ,'', 0) as BNKLZ,
		coalesce(BRNCH,'', 0) as BRNCH,
		coalesce(CHKME,'', 0) as CHKME,
		COALESCE(REGEXP_REPLACE(try_to_date(`ERDAT`),'-',''),'') as `ERDAT`,
		ERNAM as ERNAM,
		coalesce(IBAN_RULE,'', 0) as IBAN_RULE,
		Case when `LOEVM`='X' then 'true' else 'false' end as `LOEVM`,
		coalesce(ORT01,'', 0) as ORT01,
		coalesce(PROVZ,'', 0) as PROVZ,
		coalesce(PSKTO,'', 0) as PSKTO,
		coalesce(RCCODE,'', 0) as RCCODE,
		SDD_B2B as SDD_B2B,
		SDD_COR1 as SDD_COR1,
		SDD_RTRANS as SDD_RTRANS,
		coalesce(STRAS,'', 0) as STRAS,
		coalesce(SWIFT,'', 0) as SWIFT,
		coalesce(VERS,'', 0) as VERS,
		Case when `XPGRO`='X' then 'true' else 'false' end as `XPGRO`,
		coalesce(ZACC_LEN,'', 0) as ZACC_LEN,
		Case when `ZNOCHECK`='X' then 'true' else 'false' end as `ZNOCHECK`,
		ZRES1 as ZRES1,
		ZRES10 as ZRES10,
		ZRES2 as ZRES2,
		ZRES3 as ZRES3,
		ZRES4 as ZRES4,
		ZRES5 as ZRES5,
		ZRES6 as ZRES6,
		ZRES7 as ZRES7,
		ZRES8 as ZRES8,
		ZRES9 as ZRES9,
		UPDATE_DATE as UPDATE_DATE,
		UPDATE_TIME as UPDATE_TIME
    FROM source_data 
),

type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		BANKL,
		BANKS,
		MANDT,
		ADRNR,
		BANKA,
		BGRUP,
		BICKY,
		BNKLZ,
		BRNCH,
		CHKME,
		ERDAT,
		ERNAM,
		IBAN_RULE,
		LOEVM,
		ORT01,
		PROVZ,
		PSKTO,
		RCCODE,
		SDD_B2B,
		SDD_COR1,
		SDD_RTRANS,
		STRAS,
		SWIFT,
		VERS,
		XPGRO,
		ZACC_LEN,
		ZNOCHECK,
		ZRES1,
		ZRES10,
		ZRES2,
		ZRES3,
		ZRES4,
		ZRES5,
		ZRES6,
		ZRES7,
		ZRES8,
		ZRES9,
		UPDATE_DATE,
		UPDATE_TIME
    FROM transform_data 
)

	select * from type_data