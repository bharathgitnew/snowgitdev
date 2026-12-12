{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='TELCUSTOMER_BUSINESS_PARTNER',
    unique_key = ['BUSINESS_PARTNER_ID']
) }}

with source_data as
(
    SELECT
        _FILENAME
        ,_FILEDATE
        ,try_variant_get(JSONFIELD, '$["BUSINESS_PARTNER_ID"]', 'DECIMAL(38,9)') AS BUSINESS_PARTNER_ID
        ,try_variant_get(JSONFIELD, '$["NAME"]', 'STRING') AS NAME
        ,try_variant_get(JSONFIELD, '$["CURRENCY_CODE"]', 'STRING') AS CURRENCY_CODE
        ,try_variant_get(JSONFIELD, '$["BIS_CUSTOMER_CODE"]', 'STRING') AS BIS_CUSTOMER_CODE
        ,try_variant_get(JSONFIELD, '$["TEL_REGION"]', 'STRING') AS TEL_REGION
        ,try_variant_get(JSONFIELD, '$["PARENT_BUSINESS_PARTNER_ID"]', 'DECIMAL(38,9)') AS PARENT_BUSINESS_PARTNER_ID
        ,try_variant_get(JSONFIELD, '$["ENG_NAME"]', 'STRING') AS ENG_NAME
        ,try_variant_get(JSONFIELD, '$["ACCEPT_NDA"]', 'DECIMAL(38,9)') AS ACCEPT_NDA
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["NDA_MODIFIED_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS NDA_MODIFIED_DATE
        ,try_variant_get(JSONFIELD, '$["NDA_MODIFIED_BY"]', 'STRING') AS NDA_MODIFIED_BY
    FROM {{ source("TELCUSTOMER", "BUSINESS_PARTNER") }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TELCUSTOMER", "BUSINESS_PARTNER") }})
)

,transform_data as
(
    SELECT
        BUSINESS_PARTNER_ID,
        NAME,
        CURRENCY_CODE,
        BIS_CUSTOMER_CODE,
        TEL_REGION,
        PARENT_BUSINESS_PARTNER_ID,
        ENG_NAME,
        ACCEPT_NDA,
        NDA_MODIFIED_DATE,
        NDA_MODIFIED_BY,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _Row_Hash
    FROM source_data
)
,type_data as 
(
    select
        cast(BUSINESS_PARTNER_ID as NUMBER(38,0)) as BUSINESS_PARTNER_ID,
        cast(NAME as VARCHAR(16777216)) as NAME,
        cast(CURRENCY_CODE as VARCHAR(16777216)) as CURRENCY_CODE,
        cast(BIS_CUSTOMER_CODE as VARCHAR(16777216)) as BIS_CUSTOMER_CODE,
        cast(TEL_REGION as VARCHAR(16777216)) as TEL_REGION,
        cast(PARENT_BUSINESS_PARTNER_ID as NUMBER(38,0)) as PARENT_BUSINESS_PARTNER_ID,
        cast(ENG_NAME as VARCHAR(16777216)) as ENG_NAME,
        cast(ACCEPT_NDA as NUMBER(38,0)) as ACCEPT_NDA,
        cast(NDA_MODIFIED_DATE as TIMESTAMP_NTZ) as NDA_MODIFIED_DATE,
        cast(NDA_MODIFIED_BY as VARCHAR(16777216)) as NDA_MODIFIED_BY,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH
    from transform_data
    )
select * from type_data