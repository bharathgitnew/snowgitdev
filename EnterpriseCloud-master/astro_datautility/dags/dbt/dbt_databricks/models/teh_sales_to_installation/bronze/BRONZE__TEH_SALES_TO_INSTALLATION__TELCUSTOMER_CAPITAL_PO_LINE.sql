{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='TELCUSTOMER_CAPITAL_PO_LINE',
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
        ,try_variant_get(JSONFIELD, '$["LINE_NUMBER"]', 'STRING') AS LINE_NUMBER
        ,try_variant_get(JSONFIELD, '$["SUB_LINE_NUMBER"]', 'STRING') AS SUB_LINE_NUMBER
        ,try_variant_get(JSONFIELD, '$["ACTION_CODE"]', 'STRING') AS ACTION_CODE
        ,try_variant_get(JSONFIELD, '$["ITEM_NUMBER"]', 'STRING') AS ITEM_NUMBER
        ,try_variant_get(JSONFIELD, '$["CUSTOMER_ITEM_NUMBER"]', 'STRING') AS CUSTOMER_ITEM_NUMBER
        ,try_variant_get(JSONFIELD, '$["ITEM_DESCRIPTION"]', 'STRING') AS ITEM_DESCRIPTION
        ,try_variant_get(JSONFIELD, '$["COMMENTS"]', 'STRING') AS COMMENTS
        ,try_variant_get(JSONFIELD, '$["SPECIAL_HANDLING_INSTRUCTION"]', 'STRING') AS SPECIAL_HANDLING_INSTRUCTION
        ,try_variant_get(JSONFIELD, '$["TAX_EXEMPT"]', 'STRING') AS TAX_EXEMPT
        ,try_variant_get(JSONFIELD, '$["TAX_EXEMPT_CODE"]', 'STRING') AS TAX_EXEMPT_CODE
        ,try_variant_get(JSONFIELD, '$["CURRENCY"]', 'STRING') AS CURRENCY
        ,try_variant_get(JSONFIELD, '$["AMOUNT"]', 'DECIMAL(38,9)') AS AMOUNT
        ,try_variant_get(JSONFIELD, '$["DROP_SHIP"]', 'STRING') AS DROP_SHIP
        ,try_variant_get(JSONFIELD, '$["CARRIER_CODE"]', 'STRING') AS CARRIER_CODE
        ,try_variant_get(JSONFIELD, '$["FOB_CODE"]', 'STRING') AS FOB_CODE
        ,try_variant_get(JSONFIELD, '$["SHIPPING_SERVICE_LEVEL_CODE"]', 'STRING') AS SHIPPING_SERVICE_LEVEL_CODE
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["REQUESTED_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS REQUESTED_DATE
        ,try_variant_get(JSONFIELD, '$["REQUESTED_EVENT"]', 'STRING') AS REQUESTED_EVENT
        ,try_variant_get(JSONFIELD, '$["SHIP_TO_LOCATION_ID"]', 'STRING') AS SHIP_TO_LOCATION_ID
        ,try_variant_get(JSONFIELD, '$["SHIP_TO_NAME"]', 'STRING') AS SHIP_TO_NAME
        ,try_variant_get(JSONFIELD, '$["SHIP_TO_ADDRESS_1"]', 'STRING') AS SHIP_TO_ADDRESS_1
        ,try_variant_get(JSONFIELD, '$["SHIP_TO_ADDRESS_2"]', 'STRING') AS SHIP_TO_ADDRESS_2
        ,try_variant_get(JSONFIELD, '$["SHIP_TO_ADDRESS_3"]', 'STRING') AS SHIP_TO_ADDRESS_3
        ,try_variant_get(JSONFIELD, '$["SHIP_TO_CITY"]', 'STRING') AS SHIP_TO_CITY
        ,try_variant_get(JSONFIELD, '$["SHIP_TO_REGION"]', 'STRING') AS SHIP_TO_REGION
        ,try_variant_get(JSONFIELD, '$["SHIP_TO_COUNTRY"]', 'STRING') AS SHIP_TO_COUNTRY
        ,try_variant_get(JSONFIELD, '$["SHIP_TO_POSTAL_CODE"]', 'STRING') AS SHIP_TO_POSTAL_CODE
        ,try_variant_get(JSONFIELD, '$["QTY"]', 'DECIMAL(38,9)') AS QTY
        ,try_variant_get(JSONFIELD, '$["UOM"]', 'STRING') AS UOM
        ,try_variant_get(JSONFIELD, '$["REQUESTED_UNIT_PRICE"]', 'DECIMAL(38,9)') AS REQUESTED_UNIT_PRICE
        ,try_variant_get(JSONFIELD, '$["QUOTE_NUMBER"]', 'STRING') AS QUOTE_NUMBER
        ,try_variant_get(JSONFIELD, '$["ENTITY_CODE"]', 'STRING') AS ENTITY_CODE
        ,try_variant_get(JSONFIELD, '$["TECHNOLOGY_CODE"]', 'STRING') AS TECHNOLOGY_CODE
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DESIGNATED_DELIVERY_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS DESIGNATED_DELIVERY_DATE
        ,try_variant_get(JSONFIELD, '$["CAPITAL_CATEGORY_CODE"]', 'STRING') AS CAPITAL_CATEGORY_CODE
        ,try_variant_get(JSONFIELD, '$["MODEL_ID"]', 'STRING') AS MODEL_ID
        ,try_variant_get(JSONFIELD, '$["PURCHASING_TEAM_CODE"]', 'STRING') AS PURCHASING_TEAM_CODE
        ,try_variant_get(JSONFIELD, '$["DRAFT_DIRECTION_CODE"]', 'STRING') AS DRAFT_DIRECTION_CODE
        ,try_variant_get(JSONFIELD, '$["HANDEDNESS_ORIENTATION_CODE"]', 'STRING') AS HANDEDNESS_ORIENTATION_CODE
        ,try_variant_get(JSONFIELD, '$["COPY_EXACT_ID"]', 'STRING') AS COPY_EXACT_ID
        ,try_variant_get(JSONFIELD, '$["CONTRACT_ID"]', 'STRING') AS CONTRACT_ID
        ,try_variant_get(JSONFIELD, '$["REV"]', 'DECIMAL(38,9)') AS REV
        ,try_variant_get(JSONFIELD, '$["TEL_LINE_STATUS"]', 'STRING') AS TEL_LINE_STATUS
        ,try_variant_get(JSONFIELD, '$["REASON"]', 'STRING') AS REASON
        ,try_variant_get(JSONFIELD, '$["INCO_TERM"]', 'STRING') AS INCO_TERM
        ,try_variant_get(JSONFIELD, '$["SHIPPING_CONDITION"]', 'STRING') AS SHIPPING_CONDITION
        ,try_variant_get(JSONFIELD, '$["SHIPPING_INSTRUCTION"]', 'STRING') AS SHIPPING_INSTRUCTION
        ,try_variant_get(JSONFIELD, '$["DISCLAIMER"]', 'STRING') AS DISCLAIMER
        ,try_variant_get(JSONFIELD, '$["TENDER_DATE"]', 'STRING') AS TENDER_DATE
        ,try_variant_get(JSONFIELD, '$["REQUESTED_TENDER_DATE"]', 'STRING') AS REQUESTED_TENDER_DATE
        ,try_variant_get(JSONFIELD, '$["INTERNAL_MODEL_IDENTIFIER"]', 'STRING') AS INTERNAL_MODEL_IDENTIFIER
        ,try_variant_get(JSONFIELD, '$["HIGH_ALTITUDE_INDICATOR"]', 'STRING') AS HIGH_ALTITUDE_INDICATOR
        ,try_variant_get(JSONFIELD, '$["FACTORY_LAYOUT_CODE"]', 'STRING') AS FACTORY_LAYOUT_CODE
        ,try_variant_get(JSONFIELD, '$["PRE_FAC_KIT_MATERIAL_MASTER_ID"]', 'STRING') AS PRE_FAC_KIT_MATERIAL_MASTER_ID
        ,try_variant_get(JSONFIELD, '$["SUPPLIER_PRE_CONTAMINATION_IND"]', 'STRING') AS SUPPLIER_PRE_CONTAMINATION_IND
        ,try_variant_get(JSONFIELD, '$["GEOGRAPHY_PWR_REQUIREMENT_CODE"]', 'STRING') AS GEOGRAPHY_PWR_REQUIREMENT_CODE
        ,try_variant_get(JSONFIELD, '$["ESA"]', 'STRING') AS ESA
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["STATUS_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS STATUS_DT
        ,try_variant_get(JSONFIELD, '$["QRF_QUOTE_ID"]', 'DECIMAL(38,9)') AS QRF_QUOTE_ID
        ,try_variant_get(JSONFIELD, '$["QRF_QUOTE_SEQ"]', 'DECIMAL(38,9)') AS QRF_QUOTE_SEQ
        ,try_variant_get(JSONFIELD, '$["detected_quote_number"]', 'STRING') AS DETECTED_QUOTE_NUMBER
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["last_modified_by_dt"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS LAST_MODIFIED_BY_DT
        ,try_variant_get(JSONFIELD, '$["prov_status"]', 'STRING') AS PROV_STATUS
    FROM {{ source("TELCUSTOMER", "CAPITAL_PO_LINE") }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TELCUSTOMER", "CAPITAL_PO_LINE") }})
)
,transform_data as
(
    SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID
        ,SHA2('hash_me', 256) AS _ROW_HASH
        ,MESSAGE_ID
        ,PO_NUMBER
        ,LINE_NUMBER
        ,SUB_LINE_NUMBER
        ,ACTION_CODE
        ,ITEM_NUMBER
        ,CUSTOMER_ITEM_NUMBER
        ,ITEM_DESCRIPTION
        ,COMMENTS
        ,SPECIAL_HANDLING_INSTRUCTION
        ,TAX_EXEMPT
        ,TAX_EXEMPT_CODE
        ,CURRENCY
        ,AMOUNT
        ,DROP_SHIP
        ,CARRIER_CODE
        ,FOB_CODE
        ,SHIPPING_SERVICE_LEVEL_CODE
        ,REQUESTED_DATE
        ,REQUESTED_EVENT
        ,SHIP_TO_LOCATION_ID
        ,SHIP_TO_NAME
        ,SHIP_TO_ADDRESS_1
        ,SHIP_TO_ADDRESS_2
        ,SHIP_TO_ADDRESS_3
        ,SHIP_TO_CITY
        ,SHIP_TO_REGION
        ,SHIP_TO_COUNTRY
        ,SHIP_TO_POSTAL_CODE
        ,QTY
        ,UOM
        ,REQUESTED_UNIT_PRICE
        ,QUOTE_NUMBER
        ,ENTITY_CODE
        ,TECHNOLOGY_CODE
        ,DESIGNATED_DELIVERY_DATE
        ,CAPITAL_CATEGORY_CODE
        ,MODEL_ID
        ,PURCHASING_TEAM_CODE
        ,DRAFT_DIRECTION_CODE
        ,HANDEDNESS_ORIENTATION_CODE
        ,COPY_EXACT_ID
        ,CONTRACT_ID
        ,REV
        ,TEL_LINE_STATUS
        ,REASON
        ,INCO_TERM
        ,SHIPPING_CONDITION
        ,SHIPPING_INSTRUCTION
        ,DISCLAIMER
        ,TENDER_DATE
        ,REQUESTED_TENDER_DATE
        ,INTERNAL_MODEL_IDENTIFIER
        ,HIGH_ALTITUDE_INDICATOR
        ,FACTORY_LAYOUT_CODE
        ,PRE_FAC_KIT_MATERIAL_MASTER_ID
        ,SUPPLIER_PRE_CONTAMINATION_IND
        ,GEOGRAPHY_PWR_REQUIREMENT_CODE
        ,ESA
        ,STATUS_DT
        ,QRF_QUOTE_ID
        ,QRF_QUOTE_SEQ
        ,DETECTED_QUOTE_NUMBER
        ,LAST_MODIFIED_BY_DT
        ,PROV_STATUS
    FROM source_data
)
,type_data as 
(
    select
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        MESSAGE_ID,
        PO_NUMBER,
        LINE_NUMBER,
        SUB_LINE_NUMBER,
        ACTION_CODE,
        ITEM_NUMBER,
        CUSTOMER_ITEM_NUMBER,
        ITEM_DESCRIPTION,
        COMMENTS,
        SPECIAL_HANDLING_INSTRUCTION,
        TAX_EXEMPT,
        TAX_EXEMPT_CODE,
        CURRENCY,
        cast(AMOUNT as NUMBER(38,0)) as AMOUNT,
        DROP_SHIP,
        CARRIER_CODE,
        FOB_CODE,
        SHIPPING_SERVICE_LEVEL_CODE,
        cast(REQUESTED_DATE as TIMESTAMP_NTZ) as REQUESTED_DATE,
        REQUESTED_EVENT,
        SHIP_TO_LOCATION_ID,
        SHIP_TO_NAME,
        SHIP_TO_ADDRESS_1,
        SHIP_TO_ADDRESS_2,
        SHIP_TO_ADDRESS_3,
        SHIP_TO_CITY,
        SHIP_TO_REGION,
        SHIP_TO_COUNTRY,
        SHIP_TO_POSTAL_CODE,
        cast(QTY as NUMBER(38,0)) as QTY,
        UOM,
        cast(REQUESTED_UNIT_PRICE as NUMBER(38,0)) as REQUESTED_UNIT_PRICE,
        QUOTE_NUMBER,
        ENTITY_CODE,
        TECHNOLOGY_CODE,
        cast(DESIGNATED_DELIVERY_DATE as TIMESTAMP_NTZ) as DESIGNATED_DELIVERY_DATE,
        CAPITAL_CATEGORY_CODE,
        MODEL_ID,
        PURCHASING_TEAM_CODE,
        DRAFT_DIRECTION_CODE,
        HANDEDNESS_ORIENTATION_CODE,
        COPY_EXACT_ID,
        CONTRACT_ID,
        cast(REV as NUMBER(38,0)) as REV,
        TEL_LINE_STATUS,
        REASON,
        INCO_TERM,
        SHIPPING_CONDITION,
        SHIPPING_INSTRUCTION,
        DISCLAIMER,
        TENDER_DATE,
        REQUESTED_TENDER_DATE,
        INTERNAL_MODEL_IDENTIFIER,
        HIGH_ALTITUDE_INDICATOR,
        FACTORY_LAYOUT_CODE,
        PRE_FAC_KIT_MATERIAL_MASTER_ID,
        SUPPLIER_PRE_CONTAMINATION_IND,
        GEOGRAPHY_PWR_REQUIREMENT_CODE,
        ESA,
        cast(STATUS_DT as TIMESTAMP_NTZ) as STATUS_DT,
        cast(QRF_QUOTE_ID as NUMBER(38,0)) as QRF_QUOTE_ID,
        cast(QRF_QUOTE_SEQ as NUMBER(38,0)) as QRF_QUOTE_SEQ,
        DETECTED_QUOTE_NUMBER,
        cast(LAST_MODIFIED_BY_DT as TIMESTAMP_NTZ) as LAST_MODIFIED_BY_DT,
        PROV_STATUS
    from transform_data
    )
select * from type_data