{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='TELCUSTOMER_CONTACT',
    unique_key = ['ID']
) }}

with source_data as
(
    SELECT
        _FILENAME
        ,_FILEDATE
        ,try_variant_get(JSONFIELD, '$["ID"]', 'STRING') AS ID
        ,try_variant_get(JSONFIELD, '$["employeeid"]', 'STRING') AS employeeid
        ,try_variant_get(JSONFIELD, '$["cdi_totalscore"]', 'DECIMAL(38,9)') AS cdi_totalscore
        ,try_variant_get(JSONFIELD, '$["cdi_visitorkey"]', 'STRING') AS cdi_visitorkey
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["cdi_identifiedon"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS cdi_identifiedon
        ,try_variant_get(JSONFIELD, '$["tmktg_TotalPageViews"]', 'DECIMAL(38,9)') AS tmktg_TotalPageViews
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["tmktg_TotalPageViews_Date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS tmktg_TotalPageViews_Date
        ,try_variant_get(JSONFIELD, '$["tmktg_TotalPageViews_State"]', 'DECIMAL(38,9)') AS tmktg_TotalPageViews_State
        ,try_variant_get(JSONFIELD, '$["tmktg_TotalVisits"]', 'DECIMAL(38,9)') AS tmktg_TotalVisits
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["tmktg_TotalVisits_Date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS tmktg_TotalVisits_Date
        ,try_variant_get(JSONFIELD, '$["tmktg_TotalVisits_State"]', 'DECIMAL(38,9)') AS tmktg_TotalVisits_State
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["ModifiedOn"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS ModifiedOn
    FROM {{ source("TELCUSTOMER", "CONTACT") }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TELCUSTOMER", "CONTACT") }})
)

,transform_data as
(
    SELECT
        ID,
        EMPLOYEEID,
        CDI_TOTALSCORE,
        CDI_VISITORKEY,
        CDI_IDENTIFIEDON,
        TMKTG_TOTALPAGEVIEWS,
        TMKTG_TOTALPAGEVIEWS_DATE,
        TMKTG_TOTALPAGEVIEWS_STATE,
        TMKTG_TOTALVISITS,
        TMKTG_TOTALVISITS_DATE,
        TMKTG_TOTALVISITS_STATE,
        MODIFIEDON,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _Row_Hash
    FROM source_data
)
,type_data as 
(
    select
        cast(ID as VARCHAR(16777216)) as ID,
        cast(EMPLOYEEID as VARCHAR(16777216)) as EMPLOYEEID,
        cast(CDI_TOTALSCORE as NUMBER(38,0)) as CDI_TOTALSCORE,
        cast(CDI_VISITORKEY as VARCHAR(16777216)) as CDI_VISITORKEY,
        cast(CDI_IDENTIFIEDON as TIMESTAMP_NTZ) as CDI_IDENTIFIEDON,
        cast(TMKTG_TOTALPAGEVIEWS as NUMBER(38,0)) as TMKTG_TOTALPAGEVIEWS,
        cast(TMKTG_TOTALPAGEVIEWS_DATE as TIMESTAMP_NTZ) as TMKTG_TOTALPAGEVIEWS_DATE,
        cast(TMKTG_TOTALPAGEVIEWS_STATE as NUMBER(38,0)) as TMKTG_TOTALPAGEVIEWS_STATE,
        cast(TMKTG_TOTALVISITS as NUMBER(38,0)) as TMKTG_TOTALVISITS,
        cast(TMKTG_TOTALVISITS_DATE as TIMESTAMP_NTZ) as TMKTG_TOTALVISITS_DATE,
        cast(TMKTG_TOTALVISITS_STATE as NUMBER(38,0)) as TMKTG_TOTALVISITS_STATE,
        cast(MODIFIEDON as TIMESTAMP_NTZ) as MODIFIEDON,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH
    from transform_data
    )
select * from type_data