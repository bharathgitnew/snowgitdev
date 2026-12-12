{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='SAPAPI_ZCDV_T_CMTU207_TIBAN',
	transient=false
) }}

with source_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["BANKL"]', 'STRING')        AS `BANKL`,
        try_variant_get(JSONFIELD, '$["BANKN"]', 'STRING')        AS `BANKN`,
        try_variant_get(JSONFIELD, '$["BANKS"]', 'STRING')        AS `BANKS`,
        try_variant_get(JSONFIELD, '$["BKONT"]', 'STRING')        AS `BKONT`,
        try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING')      AS `DELFLAG`,
        try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING')        AS `ERDAT`,
        try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING')        AS `ERNAM`,
        try_variant_get(JSONFIELD, '$["IBAN"]', 'STRING')         AS `IBAN`,
        try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING')  AS `PSL_INSDATE`,
        try_variant_get(JSONFIELD, '$["TABKEY"]', 'STRING')       AS `TABKEY`,
        try_variant_get(JSONFIELD, '$["TABNAME"]', 'STRING')      AS `TABNAME`,
        try_variant_get(JSONFIELD, '$["VALID_FROM"]', 'STRING')   AS `VALIDFROM`,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS UPDATE_DATE
    from {{ source('SAPH','SAP_ZZM_EV_TIBAN') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_ZZM_EV_TIBAN'
        )
QUALIFY ROW_NUMBER() OVER ( PARTITION BY BANKL, BANKN, BANKS, BKONT ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
),
transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		MANDT as MANDT,
		BANKS as BANKS,
		BANKL as BANKL,
		BANKN as BANKN,
		BKONT as BKONT,
		IBAN as IBAN,
		COALESCE(REGEXP_REPLACE(try_to_date(`VALIDFROM`),'-',''),'') as `VALIDFROM`,
		ERNAM as ERNAM,
		COALESCE(REGEXP_REPLACE(try_to_date(`ERDAT`),'-',''),'') as `ERDAT`,
		TABNAME as TABNAME,
		TABKEY as TABKEY,
		UPDATE_DATE as UPDATE_DATE
    FROM source_data
),
type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		MANDT,
		BANKS,
		BANKL,
		BANKN,
		BKONT,
		IBAN,
		VALIDFROM,
		ERNAM,
		ERDAT,
		TABNAME,
		TABKEY,
		UPDATE_DATE
    FROM transform_data
)
select * from type_data