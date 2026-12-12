{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='TELCUSTOMER_CAPITAL_PO_HEADER',
    unique_key = []
) }}

-- Full Refresh is Records from Latest File
-- Incremental is Records from Latest File

with source_data as
(
    SELECT
         _FILENAME
        ,_FILEDATE
        ,try_variant_get(JSONFIELD, '$["MESSAGE_ID"]', 'STRING') AS MESSAGE_ID
        ,try_variant_get(JSONFIELD, '$["PO_NUMBER"]', 'STRING') AS PO_NUMBER
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["PO_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS PO_DATE
        ,try_variant_get(JSONFIELD, '$["PO_TYPE"]', 'STRING') AS PO_TYPE
        ,try_variant_get(JSONFIELD, '$["DOCUMENT_FUNCTION"]', 'STRING') AS DOCUMENT_FUNCTION
        ,try_variant_get(JSONFIELD, '$["COMMENTS"]', 'STRING') AS COMMENTS
        ,try_variant_get(JSONFIELD, '$["CURRENCY"]', 'STRING') AS CURRENCY
        ,try_variant_get(JSONFIELD, '$["AMOUNT"]', 'DECIMAL(38,9)') AS AMOUNT
        ,try_variant_get(JSONFIELD, '$["ACCOUNT_NUMBER"]', 'STRING') AS ACCOUNT_NUMBER
        ,try_variant_get(JSONFIELD, '$["PAYMENT_CONDITION"]', 'STRING') AS PAYMENT_CONDITION
        ,try_variant_get(JSONFIELD, '$["NET_TERMS_DAYS"]', 'DECIMAL(38,9)') AS NET_TERMS_DAYS
        ,try_variant_get(JSONFIELD, '$["PERCENT_DUE"]', 'DECIMAL(38,9)') AS PERCENT_DUE
        ,try_variant_get(JSONFIELD, '$["DISCOUNT_DAYS"]', 'DECIMAL(38,9)') AS DISCOUNT_DAYS
        ,try_variant_get(JSONFIELD, '$["DISCOUNT_PERCENT"]', 'DECIMAL(38,9)') AS DISCOUNT_PERCENT
        ,try_variant_get(JSONFIELD, '$["CONTACT_NAME"]', 'STRING') AS CONTACT_NAME
        ,try_variant_get(JSONFIELD, '$["CONTACT_EMAIL"]', 'STRING') AS CONTACT_EMAIL
        ,try_variant_get(JSONFIELD, '$["CONTACT_PHONE"]', 'STRING') AS CONTACT_PHONE
        ,try_variant_get(JSONFIELD, '$["BILL_TO_LOCATION_ID"]', 'STRING') AS BILL_TO_LOCATION_ID
        ,try_variant_get(JSONFIELD, '$["BILL_TO_NAME"]', 'STRING') AS BILL_TO_NAME
        ,try_variant_get(JSONFIELD, '$["BILL_TO_ADDRESS_1"]', 'STRING') AS BILL_TO_ADDRESS_1
        ,try_variant_get(JSONFIELD, '$["BILL_TO_ADDRESS_2"]', 'STRING') AS BILL_TO_ADDRESS_2
        ,try_variant_get(JSONFIELD, '$["BILL_TO_ADDRESS_3"]', 'STRING') AS BILL_TO_ADDRESS_3
        ,try_variant_get(JSONFIELD, '$["BILL_TO_CITY"]', 'STRING') AS BILL_TO_CITY
        ,try_variant_get(JSONFIELD, '$["BILL_TO_REGION"]', 'STRING') AS BILL_TO_REGION
        ,try_variant_get(JSONFIELD, '$["BILL_TO_COUNTRY"]', 'STRING') AS BILL_TO_COUNTRY
        ,try_variant_get(JSONFIELD, '$["BILL_TO_POSTAL_CODE"]', 'STRING') AS BILL_TO_POSTAL_CODE
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DATA_LOAD_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS DATA_LOAD_DATE
        ,try_variant_get(JSONFIELD, '$["PIP"]', 'STRING') AS PIP
        ,try_variant_get(JSONFIELD, '$["REV"]', 'DECIMAL(38,9)') AS REV
        ,try_variant_get(JSONFIELD, '$["TEL_PO_STATUS"]', 'STRING') AS TEL_PO_STATUS
        ,try_variant_get(JSONFIELD, '$["ADDITIONAL_EMAIL"]', 'STRING') AS ADDITIONAL_EMAIL
        ,try_variant_get(JSONFIELD, '$["OVERALL_STATUS"]', 'STRING') AS OVERALL_STATUS
        ,try_variant_get(JSONFIELD, '$["REASON"]', 'STRING') AS REASON
        ,try_variant_get(JSONFIELD, '$["LAST_UPDATED_BY"]', 'DECIMAL(38,9)') AS LAST_UPDATED_BY
        ,try_variant_get(JSONFIELD, '$["WORKED_BY"]', 'DECIMAL(38,9)') AS WORKED_BY
        ,try_variant_get(JSONFIELD, '$["BU"]', 'STRING') AS BU
        ,try_variant_get(JSONFIELD, '$["SUPPLIER_ID"]', 'STRING') AS SUPPLIER_ID
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["STATUS_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS STATUS_DT
        ,try_variant_get(JSONFIELD, '$["SUB_BU"]', 'STRING') AS SUB_BU
        ,try_variant_get(JSONFIELD, '$["PURCHASING_TYPE"]', 'STRING') AS PURCHASING_TYPE
        ,try_variant_get(JSONFIELD, '$["PART_ORDER"]', 'DECIMAL(38,9)') AS PART_ORDER
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["last_modified_by_dt"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS LAST_MODIFIED_BY_DT
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["file_creation_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS FILE_CREATION_DATE
        ,try_variant_get(JSONFIELD, '$["prov_status"]', 'STRING') AS PROV_STATUS
        ,try_variant_get(JSONFIELD, '$["PAYMENT_CONDITION2"]', 'STRING') AS PAYMENT_CONDITION2
        ,try_variant_get(JSONFIELD, '$["NET_TERMS_DAYS2"]', 'DECIMAL(38,9)') AS NET_TERMS_DAYS2
        ,try_variant_get(JSONFIELD, '$["PERCENT_DUE2"]', 'DECIMAL(38,9)') AS PERCENT_DUE2
        ,try_variant_get(JSONFIELD, '$["DISCOUNT_DAYS2"]', 'DECIMAL(38,9)') AS DISCOUNT_DAYS2
        ,try_variant_get(JSONFIELD, '$["DISCOUNT_PERCENT2"]', 'DECIMAL(38,9)') AS DISCOUNT_PERCENT2
        ,try_variant_get(JSONFIELD, '$["PROP_INFO"]', 'STRING') AS PROP_INFO
    FROM {{ source("TELCUSTOMER", "CAPITAL_PO_HEADER") }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TELCUSTOMER", "CAPITAL_PO_HEADER") }})
)
,transform_data as
(
    SELECT
         source_data._Filename AS _Filename
        ,source_data._Filedate AS _Filedate
        ,'{{ invocation_id }}' AS _AUDIT_LOG_ID
        ,SHA2('hash_me', 256) AS _ROW_HASH
        ,source_data.MESSAGE_ID
        ,source_data.PO_NUMBER
        ,source_data.PO_DATE
        ,source_data.PO_TYPE
        ,source_data.DOCUMENT_FUNCTION
        ,source_data.COMMENTS
        ,source_data.CURRENCY
        ,source_data.AMOUNT
        ,source_data.ACCOUNT_NUMBER
        ,source_data.PAYMENT_CONDITION
        ,source_data.NET_TERMS_DAYS
        ,source_data.PERCENT_DUE
        ,source_data.DISCOUNT_DAYS
        ,source_data.DISCOUNT_PERCENT
        ,source_data.CONTACT_NAME
        ,source_data.CONTACT_EMAIL
        ,source_data.CONTACT_PHONE
        ,source_data.BILL_TO_LOCATION_ID
        ,source_data.BILL_TO_NAME
        ,source_data.BILL_TO_ADDRESS_1
        ,source_data.BILL_TO_ADDRESS_2
        ,source_data.BILL_TO_ADDRESS_3
        ,source_data.BILL_TO_CITY
        ,source_data.BILL_TO_REGION
        ,source_data.BILL_TO_COUNTRY
        ,source_data.BILL_TO_POSTAL_CODE
        ,source_data.DATA_LOAD_DATE
        ,source_data.PIP
        ,source_data.REV
        ,source_data.TEL_PO_STATUS
        ,source_data.ADDITIONAL_EMAIL
        ,source_data.OVERALL_STATUS
        ,source_data.REASON
        ,source_data.LAST_UPDATED_BY
        ,source_data.WORKED_BY
        ,source_data.BU
        ,source_data.SUPPLIER_ID
        ,source_data.STATUS_DT
        ,source_data.SUB_BU
        ,source_data.PURCHASING_TYPE
        ,source_data.PART_ORDER
        ,source_data.LAST_MODIFIED_BY_DT
        ,source_data.FILE_CREATION_DATE
        ,source_data.PROV_STATUS
        ,source_data.PAYMENT_CONDITION2
        ,source_data.NET_TERMS_DAYS2
        ,source_data.PERCENT_DUE2
        ,source_data.DISCOUNT_DAYS2
        ,source_data.DISCOUNT_PERCENT2
        ,source_data.PROP_INFO
FROM source_data
)
,type_data as
(
    select
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        cast(MESSAGE_ID as VARCHAR(16777216)) as MESSAGE_ID,
        cast(PO_NUMBER as VARCHAR(16777216)) as PO_NUMBER,
        cast(PO_DATE as TIMESTAMP_NTZ) as PO_DATE,
        cast(PO_TYPE as VARCHAR(16777216)) as PO_TYPE,
        cast(DOCUMENT_FUNCTION as VARCHAR(16777216)) as DOCUMENT_FUNCTION,
        cast(COMMENTS as VARCHAR(16777216)) as COMMENTS,
        cast(CURRENCY as VARCHAR(16777216)) as CURRENCY,
        cast(AMOUNT as NUMBER(38,0)) as AMOUNT,
        cast(ACCOUNT_NUMBER as VARCHAR(16777216)) as ACCOUNT_NUMBER,
        cast(PAYMENT_CONDITION as VARCHAR(16777216)) as PAYMENT_CONDITION,
        cast(NET_TERMS_DAYS as NUMBER(38,0)) as NET_TERMS_DAYS,
        cast(PERCENT_DUE as NUMBER(38,0)) as PERCENT_DUE,
        cast(DISCOUNT_DAYS as NUMBER(38,0)) as DISCOUNT_DAYS,
        cast(DISCOUNT_PERCENT as NUMBER(38,0)) as DISCOUNT_PERCENT,
        cast(CONTACT_NAME as VARCHAR(16777216)) as CONTACT_NAME,
        cast(CONTACT_EMAIL as VARCHAR(16777216)) as CONTACT_EMAIL,
        cast(CONTACT_PHONE as VARCHAR(16777216)) as CONTACT_PHONE,
        cast(BILL_TO_LOCATION_ID as VARCHAR(16777216)) as BILL_TO_LOCATION_ID,
        cast(BILL_TO_NAME as VARCHAR(16777216)) as BILL_TO_NAME,
        cast(BILL_TO_ADDRESS_1 as VARCHAR(16777216)) as BILL_TO_ADDRESS_1,
        cast(BILL_TO_ADDRESS_2 as VARCHAR(16777216)) as BILL_TO_ADDRESS_2,
        cast(BILL_TO_ADDRESS_3 as VARCHAR(16777216)) as BILL_TO_ADDRESS_3,
        cast(BILL_TO_CITY as VARCHAR(16777216)) as BILL_TO_CITY,
        cast(BILL_TO_REGION as VARCHAR(16777216)) as BILL_TO_REGION,
        cast(BILL_TO_COUNTRY as VARCHAR(16777216)) as BILL_TO_COUNTRY,
        cast(BILL_TO_POSTAL_CODE as VARCHAR(16777216)) as BILL_TO_POSTAL_CODE,
        cast(DATA_LOAD_DATE as TIMESTAMP_NTZ) as DATA_LOAD_DATE,
        cast(PIP as VARCHAR(16777216)) as PIP,
        cast(REV as NUMBER(38,0)) as REV,
        cast(TEL_PO_STATUS as VARCHAR(16777216)) as TEL_PO_STATUS,
        cast(ADDITIONAL_EMAIL as VARCHAR(16777216)) as ADDITIONAL_EMAIL,
        cast(OVERALL_STATUS as VARCHAR(16777216)) as OVERALL_STATUS,
        cast(REASON as VARCHAR(16777216)) as REASON,
        cast(LAST_UPDATED_BY as NUMBER(38,0)) as LAST_UPDATED_BY,
        cast(WORKED_BY as NUMBER(38,0)) as WORKED_BY,
        cast(BU as VARCHAR(16777216)) as BU,
        cast(SUPPLIER_ID as VARCHAR(16777216)) as SUPPLIER_ID,
        cast(STATUS_DT as TIMESTAMP_NTZ) as STATUS_DT,
        cast(SUB_BU as VARCHAR(16777216)) as SUB_BU,
        cast(PURCHASING_TYPE as VARCHAR(16777216)) as PURCHASING_TYPE,
        cast(PART_ORDER as NUMBER(38,0)) as PART_ORDER,
        cast(LAST_MODIFIED_BY_DT as TIMESTAMP_NTZ) as LAST_MODIFIED_BY_DT,
        cast(FILE_CREATION_DATE as TIMESTAMP_NTZ) as FILE_CREATION_DATE,
        cast(PROV_STATUS as VARCHAR(16777216)) as PROV_STATUS,
        cast(PAYMENT_CONDITION2 as VARCHAR(16777216)) as PAYMENT_CONDITION2,
        cast(NET_TERMS_DAYS2 as NUMBER(38,0)) as NET_TERMS_DAYS2,
        cast(PERCENT_DUE2 as NUMBER(38,2)) as PERCENT_DUE2,
        cast(DISCOUNT_DAYS2 as NUMBER(38,0)) as DISCOUNT_DAYS2,
        cast(DISCOUNT_PERCENT2 as NUMBER(38,2)) as DISCOUNT_PERCENT2,
        cast(PROP_INFO as VARCHAR(16777216)) as PROP_INFO
from transform_data
    )
select * from type_data