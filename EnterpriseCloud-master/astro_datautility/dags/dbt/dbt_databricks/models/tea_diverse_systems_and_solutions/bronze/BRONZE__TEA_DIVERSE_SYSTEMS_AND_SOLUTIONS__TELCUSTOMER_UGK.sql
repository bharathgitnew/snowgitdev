{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='TELCUSTOMER_UGK',
    unique_key = ['UGK_ID']
) }}

with source_data as
(
    SELECT
        _FILENAME
        ,_FILEDATE
        ,try_variant_get(JSONFIELD, '$["UGK_ID"]', 'DECIMAL(38,9)') AS UGK_ID
        ,try_variant_get(JSONFIELD, '$["BU"]', 'STRING') AS BU
        ,try_variant_get(JSONFIELD, '$["DOC_NUMBER"]', 'STRING') AS DOC_NUMBER
        ,try_variant_get(JSONFIELD, '$["NAME"]', 'STRING') AS NAME
        ,try_variant_get(JSONFIELD, '$["LANGUAGE"]', 'STRING') AS LANGUAGE
        ,try_variant_get(JSONFIELD, '$["FILENAME"]', 'STRING') AS FILENAME
        ,try_variant_get(JSONFIELD, '$["ACL_RULE"]', 'STRING') AS ACL_RULE
        ,try_variant_get(JSONFIELD, '$["ACL_APPLIES_TO"]', 'STRING') AS ACL_APPLIES_TO
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["CREATE_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS CREATE_DT
        ,try_variant_get(JSONFIELD, '$["UPDATE_BY"]', 'STRING') AS UPDATE_BY
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["UPDATE_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS UPDATE_DT
        ,try_variant_get(JSONFIELD, '$["ACTIVE"]', 'DECIMAL(38,9)') AS ACTIVE
        ,try_variant_get(JSONFIELD, '$["PUBLISH_MONTH"]', 'STRING') AS PUBLISH_MONTH
        ,try_variant_get(JSONFIELD, '$["PUBLISH_YEAR"]', 'STRING') AS PUBLISH_YEAR
        ,try_variant_get(JSONFIELD, '$["BENEFIT_FORMAT"]', 'STRING') AS BENEFIT_FORMAT
    FROM {{ source("TELCUSTOMER", "UGK") }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TELCUSTOMER", "UGK") }})
)

,transform_data as
(
    SELECT
        UGK_ID,
        BU,
        DOC_NUMBER,
        NAME,
        LANGUAGE,
        FILENAME,
        ACL_RULE,
        ACL_APPLIES_TO,
        CREATE_DT,
        UPDATE_BY,
        UPDATE_DT,
        ACTIVE,
        PUBLISH_MONTH,
        PUBLISH_YEAR,
        BENEFIT_FORMAT,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _Row_Hash
    FROM source_data
)

,type_data as 
(
    select
        cast(UGK_ID as NUMBER(38,0)) as UGK_ID,
        cast(BU as VARCHAR(16777216)) as BU,
        cast(DOC_NUMBER as VARCHAR(16777216)) as DOC_NUMBER,
        cast(NAME as VARCHAR(16777216)) as NAME,
        cast(LANGUAGE as VARCHAR(16777216)) as LANGUAGE,
        cast(FILENAME as VARCHAR(16777216)) as FILENAME,
        cast(ACL_RULE as VARCHAR(16777216)) as ACL_RULE,
        cast(ACL_APPLIES_TO as VARCHAR(16777216)) as ACL_APPLIES_TO,
        cast(CREATE_DT as TIMESTAMP_NTZ) as CREATE_DT,
        cast(UPDATE_BY as VARCHAR(16777216)) as UPDATE_BY,
        cast(UPDATE_DT as TIMESTAMP_NTZ) as UPDATE_DT,
        cast(ACTIVE as NUMBER(38,0)) as ACTIVE,
        cast(PUBLISH_MONTH as VARCHAR(16777216)) as PUBLISH_MONTH,
        cast(PUBLISH_YEAR as VARCHAR(16777216)) as PUBLISH_YEAR,
        cast(BENEFIT_FORMAT as VARCHAR(16777216)) as BENEFIT_FORMAT,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH
    from transform_data
    )
select * from type_data