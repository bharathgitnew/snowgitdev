{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='SAPO_MATERIAL_MASTER_LEGAL_CONTROL',
    unique_key = ['MANDT',
    'MATNR',
    'ALAND']
) }}

with source_data as (
	SELECT 
	_CAPTUREDATETIME,
	MANDT,
	MATNR,
	ALAND,
	GEGRU,
	ALNUM,
	EMBGR,
	PMAST,
	SECGK
	FROM {{ source("SAP_ORACLE_LIVE", "MAEX") }}
        
)
,
transform_data as 
(
    SELECT
    _CAPTUREDATETIME,
    '{{ invocation_id }}' AS _AUDIT_LOG_ID,
    SHA2('hash_me', 256) as _ROW_HASH,
	MANDT as MANDT,
	MATNR as MATNR,
	ALAND as ALAND,
	GEGRU as GEGRU,
	ALNUM as ALNUM,
	EMBGR as EMBGR,
	PMAST as PMAST,
	SECGK as SECGK
	FROM SOURCE_DATA
), 
type_data as 
(
    SELECT 
    CAST(_CAPTUREDATETIME AS TIMESTAMP_LTZ(9)) AS _CAPTUREDATETIME,
    CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
    CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
	MANDT,
	MATNR,
	ALAND,
	GEGRU,
	ALNUM,
	EMBGR,
	PMAST,
	SECGK
FROM TRANSFORM_DATA
)

SELECT * FROM TYPE_DATA