{{ config(
        materialized='tel_incremental',
        incremental_strategy='merge',
        alias='SAPO_ROUTES_TEXTS',
        unique_key = ['MANDT',
    'SPRAS',
    'ROUTE'],
        transient=false
) }}

with source_data as (
	SELECT 
	_CAPTUREDATETIME,
	MANDT,
	SPRAS,
	ROUTE,
	BEZEI
	FROM {{source('SAP_ORACLE_LIVE', 'TVROT')}}
),


transform_data as 
(
SELECT
    _CAPTUREDATETIME,
    '{{ invocation_id }}' AS _AUDIT_LOG_ID,
    SHA2('hash_me', 256) as _ROW_HASH,
	MANDT as MANDT,
	SPRAS as SPRAS,
	ROUTE as ROUTE,
	BEZEI as BEZEI
	FROM SOURCE_DATA
), 

type_data as 
(
SELECT 
	CAST(_CAPTUREDATETIME AS TIMESTAMP_LTZ(9)) AS _CAPTUREDATETIME,
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
	MANDT,
	SPRAS,
	ROUTE,
	BEZEI
FROM TRANSFORM_DATA
)
 
SELECT * FROM TYPE_DATA