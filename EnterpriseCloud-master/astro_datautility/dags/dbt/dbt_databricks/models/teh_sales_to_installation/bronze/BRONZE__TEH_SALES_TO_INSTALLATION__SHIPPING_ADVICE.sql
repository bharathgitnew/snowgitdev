{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='Shipping_Advice',
    unique_key = []
) }}

-- Full Refresh is Records from Latest File
-- Incremental is Records from Latest File

with source_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["SERIAL_NBR"]', 'STRING') AS SERIAL_NBR,
        try_variant_get(JSONFIELD, '$["SERIAL_LINE_NBR"]', 'STRING') AS SERIAL_LINE_NBR,
        try_variant_get(JSONFIELD, '$["INVOICE_TO"]', 'STRING') AS INVOICE_TO,
        try_variant_get(JSONFIELD, '$["SHIP_TO"]', 'STRING') AS SHIP_TO,
        try_variant_get(JSONFIELD, '$["ATTENTION"]', 'STRING') AS ATTENTION,
        try_variant_get(JSONFIELD, '$["INVOICE_NBR"]', 'STRING') AS INVOICE_NBR,
        try_variant_get(JSONFIELD, '$["INVOICE_LINE_NBR"]', 'STRING') AS INVOICE_LINE_NBR,
        try_variant_get(JSONFIELD, '$["ORDER_NBR"]', 'STRING') AS ORDER_NBR,
        try_variant_get(JSONFIELD, '$["ORDER_LINE_NBR"]', 'STRING') AS ORDER_LINE_NBR,
        REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["INVOICE_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS INVOICE_DATE,
        try_variant_get(JSONFIELD, '$["FORWARDER_NAME"]', 'STRING') AS FORWARDER_NAME,
        try_variant_get(JSONFIELD, '$["CUSTOMER_NAME"]', 'STRING') AS CUSTOMER_NAME,
        try_variant_get(JSONFIELD, '$["TOTAL_CARTONS"]', 'DECIMAL(38,9)') AS TOTAL_CARTONS,
        try_variant_get(JSONFIELD, '$["CARTON_NBR"]', 'DECIMAL(38,9)') AS CARTON_NBR,
        try_variant_get(JSONFIELD, '$["WEIGHT"]', 'DECIMAL(38,9)') AS WEIGHT,
        try_variant_get(JSONFIELD, '$["LENGTH"]', 'DECIMAL(38,9)') AS LENGTH,
        try_variant_get(JSONFIELD, '$["WIDTH"]', 'DECIMAL(38,9)') AS WIDTH,
        try_variant_get(JSONFIELD, '$["HEIGHT"]', 'DECIMAL(38,9)') AS HEIGHT,
        try_variant_get(JSONFIELD, '$["MAWB_NBR"]', 'STRING') AS MAWB_NBR,
        try_variant_get(JSONFIELD, '$["HAWB_NBR"]', 'STRING') AS HAWB_NBR,
        try_variant_get(JSONFIELD, '$["FLIGHT_NBR"]', 'STRING') AS FLIGHT_NBR,
        REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DEPARTURE_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS DEPARTURE_DATE,
        REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["ESTIMATED_ARRIVAL_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS ESTIMATED_ARRIVAL_DATE,
        try_variant_get(JSONFIELD, '$["BU_CODE"]', 'STRING') AS BU_CODE,
        try_variant_get(JSONFIELD, '$["CURRENCY"]', 'STRING') AS CURRENCY,
        try_variant_get(JSONFIELD, '$["PORT_OF_ENTRY"]', 'STRING') AS PORT_OF_ENTRY,
        try_variant_get(JSONFIELD, '$["EXPORT_HANDLING_FEE"]', 'STRING') AS EXPORT_HANDLING_FEE,
        try_variant_get(JSONFIELD, '$["TOOL_TYPE"]', 'STRING') AS TOOL_TYPE,
        try_variant_get(JSONFIELD, '$["PART_NBR"]', 'STRING') AS PART_NBR,
        try_variant_get(JSONFIELD, '$["PART_DESCR"]', 'STRING') AS PART_DESCR,
        try_variant_get(JSONFIELD, '$["DELIVERY_QTY"]', 'DECIMAL(38,9)') AS DELIVERY_QTY,
        try_variant_get(JSONFIELD, '$["UNIT_MEASURE"]', 'STRING') AS UNIT_MEASURE,
        try_variant_get(JSONFIELD, '$["UNIT_PRICE"]', 'DECIMAL(38,9)') AS UNIT_PRICE,
        try_variant_get(JSONFIELD, '$["AMOUNT"]', 'DECIMAL(38,9)') AS AMOUNT,
        try_variant_get(JSONFIELD, '$["CHARGE_FLAG"]', 'STRING') AS CHARGE_FLAG,
        try_variant_get(JSONFIELD, '$["DESCR"]', 'STRING') AS DESCR,
        REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["CUSTOMS_CLEARANCE_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS CUSTOMS_CLEARANCE_DATE,
        try_variant_get(JSONFIELD, '$["COUNTRY_CODE"]', 'STRING') AS COUNTRY_CODE,
        try_variant_get(JSONFIELD, '$["SHIPMENT_COMMENTS"]', 'STRING') AS SHIPMENT_COMMENTS,
        try_variant_get(JSONFIELD, '$["SUGGESTIONS"]', 'STRING') AS SUGGESTIONS,
        try_variant_get(JSONFIELD, '$["SUGGESTIONS2"]', 'STRING') AS SUGGESTIONS2,
        REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DELIVERY_ORDER_CREATE_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS DELIVERY_ORDER_CREATE_DATE,
        REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["EXTRACT_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS EXTRACT_DATE,
        try_variant_get(JSONFIELD, '$["EXTRACT_TIME"]', 'STRING') AS EXTRACT_TIME,
        try_variant_get(JSONFIELD, '$["SHIP_ADDRESS"]', 'STRING') AS SHIP_ADDRESS,
        try_variant_get(JSONFIELD, '$["SHIP_ADDRESS2"]', 'STRING') AS SHIP_ADDRESS2,
        try_variant_get(JSONFIELD, '$["SHIP_CITY"]', 'STRING') AS SHIP_CITY,
        try_variant_get(JSONFIELD, '$["SHIP_STATE"]', 'STRING') AS SHIP_STATE,
        try_variant_get(JSONFIELD, '$["SHIP_ZIP"]', 'STRING') AS SHIP_ZIP,
        try_variant_get(JSONFIELD, '$["SHIP_COUNTRY"]', 'STRING') AS SHIP_COUNTRY,
        try_variant_get(JSONFIELD, '$["INVOICE_ADDRESS"]', 'STRING') AS INVOICE_ADDRESS,
        try_variant_get(JSONFIELD, '$["INVOICE_ADDRESS2"]', 'STRING') AS INVOICE_ADDRESS2,
        try_variant_get(JSONFIELD, '$["INVOICE_CITY"]', 'STRING') AS INVOICE_CITY,
        try_variant_get(JSONFIELD, '$["INVOICE_STATE"]', 'STRING') AS INVOICE_STATE,
        try_variant_get(JSONFIELD, '$["INVOICE_ZIP"]', 'STRING') AS INVOICE_ZIP,
        try_variant_get(JSONFIELD, '$["INVOICE_COUNTRY"]', 'STRING') AS INVOICE_COUNTRY,
        try_variant_get(JSONFIELD, '$["PAYMENT_TERMS"]', 'STRING') AS PAYMENT_TERMS,
        try_variant_get(JSONFIELD, '$["INCO_TERMS"]', 'STRING') AS INCO_TERMS,
        try_variant_get(JSONFIELD, '$["SHIP_DEPARTMENT"]', 'STRING') AS SHIP_DEPARTMENT,
        try_variant_get(JSONFIELD, '$["ABBREVIATION"]', 'STRING') AS ABBREVIATION,
        try_variant_get(JSONFIELD, '$["INV_CRATE_QTY"]', 'STRING') AS INV_CRATE_QTY,
        try_variant_get(JSONFIELD, '$["EIN"]', 'STRING') AS EIN,
        try_variant_get(JSONFIELD, '$["ORIGIN_COUNTRY"]', 'STRING') AS ORIGIN_COUNTRY,
        try_variant_get(JSONFIELD, '$["SHIPPING_CHARGE"]', 'STRING') AS SHIPPING_CHARGE,
        try_variant_get(JSONFIELD, '$["SHIPPING_CHARGE_CURRENCY"]', 'STRING') AS SHIPPING_CHARGE_CURRENCY,
        try_variant_get(JSONFIELD, '$["BUSINESS_PARTNER_ID"]', 'DECIMAL(38,9)') AS BUSINESS_PARTNER_ID,
        REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["LAST_UPDATE_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS LAST_UPDATE_DATE,
        REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["CREATE_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS CREATE_DATE
    FROM {{ source("TELCUSTOMER", "SHIPPING_ADVICE") }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TELCUSTOMER", "SHIPPING_ADVICE") }})
)
,transform_data as
(
    SELECT
         source_data.SERIAL_NBR
        ,source_data.SERIAL_LINE_NBR
        ,source_data.INVOICE_TO
        ,source_data.SHIP_TO
        ,source_data.ATTENTION
        ,source_data.INVOICE_NBR
        ,source_data.INVOICE_LINE_NBR
        ,source_data.ORDER_NBR
        ,source_data.ORDER_LINE_NBR
        ,source_data.INVOICE_DATE
        ,source_data.FORWARDER_NAME
        ,source_data.CUSTOMER_NAME
        ,source_data.TOTAL_CARTONS
        ,source_data.CARTON_NBR
        ,source_data.WEIGHT
        ,source_data.LENGTH
        ,source_data.WIDTH
        ,source_data.HEIGHT
        ,source_data.MAWB_NBR
        ,source_data.HAWB_NBR
        ,source_data.FLIGHT_NBR
        ,source_data.DEPARTURE_DATE
        ,source_data.ESTIMATED_ARRIVAL_DATE
        ,source_data.BU_CODE
        ,source_data.CURRENCY
        ,source_data.PORT_OF_ENTRY
        ,source_data.EXPORT_HANDLING_FEE
        ,source_data.TOOL_TYPE
        ,source_data.PART_NBR
        ,source_data.PART_DESCR
        ,source_data.DELIVERY_QTY
        ,source_data.UNIT_MEASURE
        ,source_data.UNIT_PRICE
        ,source_data.AMOUNT
        ,source_data.CHARGE_FLAG
        ,source_data.DESCR
        ,source_data.CUSTOMS_CLEARANCE_DATE
        ,source_data.COUNTRY_CODE
        ,source_data.SHIPMENT_COMMENTS
        ,source_data.SUGGESTIONS
        ,source_data.SUGGESTIONS2
        ,source_data.DELIVERY_ORDER_CREATE_DATE
        ,source_data.EXTRACT_DATE
        ,source_data.EXTRACT_TIME
        ,source_data.SHIP_ADDRESS
        ,source_data.SHIP_ADDRESS2
        ,source_data.SHIP_CITY
        ,source_data.SHIP_STATE
        ,source_data.SHIP_ZIP
        ,source_data.SHIP_COUNTRY
        ,source_data.INVOICE_ADDRESS
        ,source_data.INVOICE_ADDRESS2
        ,source_data.INVOICE_CITY
        ,source_data.INVOICE_STATE
        ,source_data.INVOICE_ZIP
        ,source_data.INVOICE_COUNTRY
        ,source_data.PAYMENT_TERMS
        ,source_data.INCO_TERMS
        ,source_data.SHIP_DEPARTMENT
        ,source_data.ABBREVIATION
        ,source_data.INV_CRATE_QTY
        ,source_data.EIN
        ,source_data.ORIGIN_COUNTRY
        ,source_data.SHIPPING_CHARGE
        ,source_data.SHIPPING_CHARGE_CURRENCY
        ,source_data.BUSINESS_PARTNER_ID
        ,source_data.LAST_UPDATE_DATE
        ,source_data.CREATE_DATE
		,'{{ invocation_id }}' AS _AUDIT_LOG_ID
        ,SHA2('hash_me', 256) AS _ROW_HASH
    FROM source_data
    )
,type_data as 
(
    select
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        cast(SERIAL_NBR as VARCHAR(16777216)) as SERIAL_NBR,
        cast(SERIAL_LINE_NBR as VARCHAR(16777216)) as SERIAL_LINE_NBR,
        cast(INVOICE_TO as VARCHAR(16777216)) as INVOICE_TO,
        cast(SHIP_TO as VARCHAR(16777216)) as SHIP_TO,
        cast(ATTENTION as VARCHAR(16777216)) as ATTENTION,
        cast(INVOICE_NBR as VARCHAR(16777216)) as INVOICE_NBR,
        cast(INVOICE_LINE_NBR as VARCHAR(16777216)) as INVOICE_LINE_NBR,
        cast(ORDER_NBR as VARCHAR(16777216)) as ORDER_NBR,
        cast(ORDER_LINE_NBR as VARCHAR(16777216)) as ORDER_LINE_NBR,
        cast(INVOICE_DATE as TIMESTAMP_NTZ) as INVOICE_DATE,
        cast(FORWARDER_NAME as VARCHAR(16777216)) as FORWARDER_NAME,
        cast(CUSTOMER_NAME as VARCHAR(16777216)) as CUSTOMER_NAME,
        cast(TOTAL_CARTONS as NUMBER(38,0)) as TOTAL_CARTONS,
        cast(CARTON_NBR as NUMBER(38,0)) as CARTON_NBR,
        cast(WEIGHT as NUMBER(38,0)) as WEIGHT,
        cast(LENGTH as NUMBER(38,0)) as LENGTH,
        cast(WIDTH as NUMBER(38,0)) as WIDTH,
        cast(HEIGHT as NUMBER(38,0)) as HEIGHT,
        cast(MAWB_NBR as VARCHAR(16777216)) as MAWB_NBR,
        cast(HAWB_NBR as VARCHAR(16777216)) as HAWB_NBR,
        cast(FLIGHT_NBR as VARCHAR(16777216)) as FLIGHT_NBR,
        cast(DEPARTURE_DATE as TIMESTAMP_NTZ) as DEPARTURE_DATE,
        cast(ESTIMATED_ARRIVAL_DATE as TIMESTAMP_NTZ) as ESTIMATED_ARRIVAL_DATE,
        cast(BU_CODE as VARCHAR(16777216)) as BU_CODE,
        cast(CURRENCY as VARCHAR(16777216)) as CURRENCY,
        cast(PORT_OF_ENTRY as VARCHAR(16777216)) as PORT_OF_ENTRY,
        cast(EXPORT_HANDLING_FEE as VARCHAR(16777216)) as EXPORT_HANDLING_FEE,
        cast(TOOL_TYPE as VARCHAR(16777216)) as TOOL_TYPE,
        cast(PART_NBR as VARCHAR(16777216)) as PART_NBR,
        cast(PART_DESCR as VARCHAR(16777216)) as PART_DESCR,
        cast(DELIVERY_QTY as NUMBER(38,0)) as DELIVERY_QTY,
        cast(UNIT_MEASURE as VARCHAR(16777216)) as UNIT_MEASURE,
        cast(UNIT_PRICE as NUMBER(38,0)) as UNIT_PRICE,
        cast(AMOUNT as NUMBER(38,0)) as AMOUNT,
        cast(CHARGE_FLAG as VARCHAR(16777216)) as CHARGE_FLAG,
        cast(DESCR as VARCHAR(16777216)) as DESCR,
        cast(CUSTOMS_CLEARANCE_DATE as TIMESTAMP_NTZ) as CUSTOMS_CLEARANCE_DATE,
        cast(COUNTRY_CODE as VARCHAR(16777216)) as COUNTRY_CODE,
        cast(SHIPMENT_COMMENTS as VARCHAR(16777216)) as SHIPMENT_COMMENTS,
        cast(SUGGESTIONS as VARCHAR(16777216)) as SUGGESTIONS,
        cast(SUGGESTIONS2 as VARCHAR(16777216)) as SUGGESTIONS2,
        cast(DELIVERY_ORDER_CREATE_DATE as TIMESTAMP_NTZ) as DELIVERY_ORDER_CREATE_DATE,
        cast(EXTRACT_DATE as TIMESTAMP_NTZ) as EXTRACT_DATE,
        cast(EXTRACT_TIME as VARCHAR(16777216)) as EXTRACT_TIME,
        cast(SHIP_ADDRESS as VARCHAR(16777216)) as SHIP_ADDRESS,
        cast(SHIP_ADDRESS2 as VARCHAR(16777216)) as SHIP_ADDRESS2,
        cast(SHIP_CITY as VARCHAR(16777216)) as SHIP_CITY,
        cast(SHIP_STATE as VARCHAR(16777216)) as SHIP_STATE,
        cast(SHIP_ZIP as VARCHAR(16777216)) as SHIP_ZIP,
        cast(SHIP_COUNTRY as VARCHAR(16777216)) as SHIP_COUNTRY,
        cast(INVOICE_ADDRESS as VARCHAR(16777216)) as INVOICE_ADDRESS,
        cast(INVOICE_ADDRESS2 as VARCHAR(16777216)) as INVOICE_ADDRESS2,
        cast(INVOICE_CITY as VARCHAR(16777216)) as INVOICE_CITY,
        cast(INVOICE_STATE as VARCHAR(16777216)) as INVOICE_STATE,
        cast(INVOICE_ZIP as VARCHAR(16777216)) as INVOICE_ZIP,
        cast(INVOICE_COUNTRY as VARCHAR(16777216)) as INVOICE_COUNTRY,
        cast(PAYMENT_TERMS as VARCHAR(16777216)) as PAYMENT_TERMS,
        cast(INCO_TERMS as VARCHAR(16777216)) as INCO_TERMS,
        cast(SHIP_DEPARTMENT as VARCHAR(16777216)) as SHIP_DEPARTMENT,
        cast(ABBREVIATION as VARCHAR(16777216)) as ABBREVIATION,
        cast(INV_CRATE_QTY as VARCHAR(16777216)) as INV_CRATE_QTY,
        cast(EIN as VARCHAR(16777216)) as EIN,
        cast(ORIGIN_COUNTRY as VARCHAR(16777216)) as ORIGIN_COUNTRY,
        cast(SHIPPING_CHARGE as VARCHAR(16777216)) as SHIPPING_CHARGE,
        cast(SHIPPING_CHARGE_CURRENCY as VARCHAR(16777216)) as SHIPPING_CHARGE_CURRENCY,
        cast(BUSINESS_PARTNER_ID as NUMBER(38,0)) as BUSINESS_PARTNER_ID,
        cast(LAST_UPDATE_DATE as TIMESTAMP_NTZ) as LAST_UPDATE_DATE,
        cast(CREATE_DATE as TIMESTAMP_NTZ) as CREATE_DATE
    from transform_data
    )
select * from type_data