{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    alias='CUSTOMER_GROUP'
) }}


with source_data as
(
    SELECT
        _FILENAME
        ,_FILEDATE
        ,try_variant_get(JSONFIELD, '$["CustCode"]', 'STRING') AS CustCode
        ,try_variant_get(JSONFIELD, '$["Finance"]', 'STRING') AS Finance
        ,try_variant_get(JSONFIELD, '$["Parts"]', 'STRING') AS Parts
        ,try_variant_get(JSONFIELD, '$["Service"]', 'STRING') AS Service
        ,try_variant_get(JSONFIELD, '$["Sales"]', 'STRING') AS Sales
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["CreateDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS CreateDate
        ,try_variant_get(JSONFIELD, '$["CustName"]', 'STRING') AS CustName
    FROM {{ source("LEGACY93", "CUSTOMER_GROUP") }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("LEGACY93", "CUSTOMER_GROUP") }})
)

,transform_data as 
(
    SELECT
        CustCode,
        Finance,
        Parts,
        Service,
        Sales,
        CreateDate,
        CustName,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me') AS _ROW_HASH
    FROM source_data
)
,type_data as 
(
    select
        AUDIT_LOG_ID,
        _ROW_HASH,
		CUSTCODE,
		FINANCE,
		PARTS,
		SERVICE,
		SALES,
        cast(CREATEDATE as TIMESTAMP_NTZ) as CREATEDATE,
		CUSTNAME
    from transform_data
)
select * from type_data