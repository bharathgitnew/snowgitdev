{{ config(
        materialized='tel_incremental',
        incremental_strategy='merge',
        alias='SAPO_STORAGE_TYPE_DESCRIPTIONS',
        unique_key = ['MANDT',
    'SPRAS',
    'LGNUM',
    'LGTYP'],
        transient=false
) }}

with source_data as (
	SELECT 
	_CAPTUREDATETIME,
	MANDT,
	SPRAS,
	LGNUM,
	LGTYP,
	LTYPT
	FROM {{source('SAP_ORACLE_LIVE', 'T301T')}}
),


transform_data as 
(
SELECT
    '{{ invocation_id }}' AS _AUDIT_LOG_ID,
    SHA2('hash_me', 256) as _ROW_HASH,
    _CAPTUREDATETIME,
	MANDT as MANDT,
	SPRAS as SPRAS,
	LGNUM as LGNUM,
	LGTYP as LGTYP,
	LTYPT as LTYPT
	FROM SOURCE_DATA
), 

type_data as 
(
SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
	CAST(_CAPTUREDATETIME AS TIMESTAMP_LTZ(9)) AS _CAPTUREDATETIME,
	MANDT,
	SPRAS,
	LGNUM,
	LGTYP,
	LTYPT
FROM TRANSFORM_DATA
)
 
SELECT * FROM TYPE_DATA