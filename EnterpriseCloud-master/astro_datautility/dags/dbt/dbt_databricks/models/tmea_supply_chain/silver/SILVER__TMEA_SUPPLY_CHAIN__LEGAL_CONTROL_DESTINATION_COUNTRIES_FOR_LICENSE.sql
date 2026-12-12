{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='LEGAL_CONTROL_DESTINATION_COUNTRIES_FOR_LICENSE',
    unique_key = ['CLIENT','LEGAL_REGULATION_FOR_LEGAL_CONTROL','LICENSE_TYPE','COUNTRY_OF_DESTINATION','INTERNAL_LICENSE_NUMBER'],
    transient=false
) }}

with source_data as (
    SELECT
        _CAPTUREDATETIME,
        MANDT AS CLIENT,
        GEGRU AS LEGAL_REGULATION_FOR_LEGAL_CONTROL,
        GEART AS LICENSE_TYPE,
        GENLA AS COUNTRY_OF_DESTINATION,
        GENNR AS INTERNAL_LICENSE_NUMBER,
        IS_DELETED
    from {{ ref('BRONZE__TMEA_SUPPLY_CHAIN__SAPO_LEGAL_CONTROL_DESTINATION_COUNTRIES_FOR_LICENSE') }}
),

transform_data AS (
    SELECT 
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
	    SHA2('hash_me', 256) as _ROW_HASH,
        _CAPTUREDATETIME,
        CLIENT,
        LEGAL_REGULATION_FOR_LEGAL_CONTROL,
        LICENSE_TYPE,
        COUNTRY_OF_DESTINATION,
        INTERNAL_LICENSE_NUMBER,
        IS_DELETED
    FROM source_data
),

type_data as(
    SELECT 
        cast(_AUDIT_LOG_ID as VARCHAR(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as VARCHAR(128)) as _ROW_HASH,
        cast(_CAPTUREDATETIME as TIMESTAMP_LTZ(9)) as _CAPTUREDATETIME,
        CLIENT,
        LEGAL_REGULATION_FOR_LEGAL_CONTROL,
        LICENSE_TYPE,
        COUNTRY_OF_DESTINATION,
        INTERNAL_LICENSE_NUMBER,
        IS_DELETED
    FROM transform_data
)

select * from type_data