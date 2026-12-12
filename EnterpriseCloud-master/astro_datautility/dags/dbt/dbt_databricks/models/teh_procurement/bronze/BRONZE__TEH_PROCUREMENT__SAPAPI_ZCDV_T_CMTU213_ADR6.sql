{{ config(
	materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
	alias='SAPAPI_ZCDV_T_CMTU213_ADR6',
	transient=false
) }}

with source_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["ADDRNUMBER"]', 'STRING')      AS `ADDRNUMBER`,
        try_variant_get(JSONFIELD, '$["CONSNUMBER"]', 'STRING')      AS `CONSNUMBER`,
        try_variant_get(JSONFIELD, '$["DATE_FROM"]', 'STRING')       AS `DATE_FROM`,
        try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING')         AS `DELFLAG`,
        try_variant_get(JSONFIELD, '$["FLGDEFAULT"]', 'STRING')      AS `FLGDEFAULT`,
        try_variant_get(JSONFIELD, '$["HOME_FLAG"]', 'STRING')       AS `HOME_FLAG`,
        try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING')     AS `PSL_INSDATE`,
        try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING')     AS `PSL_UPDDATE`,
        try_variant_get(JSONFIELD, '$["SMTP_ADDR"]', 'STRING')       AS `SMTP_ADDR`,
        try_variant_get(JSONFIELD, '$["SMTP_SRCH"]', 'STRING')       AS `SMTP_SRCH`,
        try_variant_get(JSONFIELD, '$["VALID_FROM"]', 'STRING')      AS `VALID_FROM`,
        try_variant_get(JSONFIELD, '$["VALID_TO"]', 'STRING')        AS `VALID_TO`,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["Client"]', 'STRING') AS CLIENT,
		try_variant_get(JSONFIELD, '$["Persnumber"]', 'STRING') AS PERSNUMBER,
		try_variant_get(JSONFIELD, '$["FlgNouse"]', 'STRING') AS FLGNOUSE,
		try_variant_get(JSONFIELD, '$["DftReceiv"]', 'STRING') AS DFTRECEIV,
		try_variant_get(JSONFIELD, '$["R3User"]', 'STRING') AS R3USER,
		try_variant_get(JSONFIELD, '$["Encode"]', 'STRING') AS ENCODE,
		try_variant_get(JSONFIELD, '$["Tnef"]', 'STRING') AS TNEF,
		try_variant_get(JSONFIELD, '$["Dataaging"]', 'STRING') AS DATAAGING,
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE
    FROM {{ source('SAPH','SAP_MMM_EV_ADR6') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_MMM_EV_ADR6'

        )

QUALIFY ROW_NUMBER() OVER ( PARTITION BY ADDRNUMBER, CLIENT, CONSNUMBER, DATE_FROM, PERSNUMBER ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
),
transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		CLIENT as CLIENT,
		ADDRNUMBER as ADDRNUMBER,
		PERSNUMBER as PERSNUMBER,
		DATE_FROM as DATE_FROM,
		LPAD(coalesce(`CONSNUMBER`,'', 0),3,'0') as `CONSNUMBER`,
		Case when `FLGDEFAULT`='X' then 'true' else 'false' end as `FLGDEFAULT`,
		FLGNOUSE as FLG_NOUSE,
		Case when `HOME_FLAG`='X' then 'true' else 'false' end as `HOME_FLAG`,
		SMTP_ADDR as SMTP_ADDR,
		SMTP_SRCH as SMTP_SRCH,
		DFTRECEIV as DFT_RECEIV,
		R3USER as R3_USER,
		ENCODE as ENCODE,
		TNEF as TNEF,
		VALID_FROM as VALID_FROM,
		VALID_TO as VALID_TO,
		DATAAGING as _DATAAGING,
		UPDATE_DATE as UPDATE_DATE
    FROM source_data
),
type_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID,
        _ROW_HASH,
		CLIENT,
		ADDRNUMBER,
		PERSNUMBER,
		DATE_FROM,
		CONSNUMBER,
		FLGDEFAULT,
		FLG_NOUSE,
		HOME_FLAG,
		SMTP_ADDR,
		SMTP_SRCH,
		DFT_RECEIV,
		R3_USER,
		ENCODE,
		TNEF,
		VALID_FROM,
		VALID_TO,
		_DATAAGING,
		UPDATE_DATE
    FROM transform_data
)
select * from type_data