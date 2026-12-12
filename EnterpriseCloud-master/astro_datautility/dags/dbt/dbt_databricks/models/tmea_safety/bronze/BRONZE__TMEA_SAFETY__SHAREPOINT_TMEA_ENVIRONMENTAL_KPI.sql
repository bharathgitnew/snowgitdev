{{ config(
      materialized='tel_incremental',
      incremental_strategy='insert_overwrite',
      alias='SHAREPOINT_TMEA_ENVIRONMENTAL_KPI',
      transient=false
) }} 

with source_data as (
	SELECT
    _FILEDATE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').id::string as ID, 
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Attachments::string as ATTACHMENTS,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').FiscalYear::string as FISCALYEAR,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').KPI::string as KPI,    
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Month::string as MONTH,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Target::string as TARGET,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Title::string as TITLE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Value::string as VALUE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').LinkTitle::string as LINKTITLE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').LinkTitleNoMenu::string as LINKTITLENOMENU
	from {{ source('SHAREPOINT','TMEA_ENVIRONMENTAL_KPI') }}
	where _FILEDATE = (SELECT MAX(_FILEDATE) from {{ source('SHAREPOINT','TMEA_ENVIRONMENTAL_KPI') }})
),

transform_data as (
	SELECT
    _FILEDATE,
	'{{ invocation_id }}' AS _AUDIT_LOG_ID,
    SHA2('hash_me', 256) as _ROW_HASH, -- Adds column to table on full refresh.
	ID,
    ATTACHMENTS,
    FISCALYEAR,
    KPI,
    MONTH,
    TARGET,
    TITLE,
    VALUE,
    LINKTITLE,
    LINKTITLENOMENU
    from source_data
),

type_data as (
	SELECT 
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        ID,
        ATTACHMENTS,
        FISCALYEAR,
        KPI,
        MONTH,
        TARGET,
        TITLE,
        VALUE,
        LINKTITLE,
        LINKTITLENOMENU
	from transform_data
)

select * from type_data