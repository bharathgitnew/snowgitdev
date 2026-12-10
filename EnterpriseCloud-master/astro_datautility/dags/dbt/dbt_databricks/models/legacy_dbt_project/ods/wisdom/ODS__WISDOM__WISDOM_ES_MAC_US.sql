{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    alias='WISDOM_ES_MAC_US'
) }}

with source_data as
(
    SELECT 
    try_variant_get(JSONFIELD, '$["LOCAL_FE_STATION"]', 'STRING') as LOCAL_FE_STATION,
    try_variant_get(JSONFIELD, '$["CUSTOMER_CODE"]', 'STRING') as CUSTOMER_CODE,
    try_variant_get(JSONFIELD, '$["COMPANY_NAME"]', 'STRING') as COMPANY_NAME,
    try_variant_get(JSONFIELD, '$["LOCATION_NAME"]', 'STRING') as LOCATION_NAME,
    try_variant_get(JSONFIELD, '$["CUSTOMER_CODE_9"]', 'STRING') as CUSTOMER_CODE_9,
    try_variant_get(JSONFIELD, '$["SALES_STATION"]', 'STRING') as SALES_STATION,
    try_variant_get(JSONFIELD, '$["BU_NAME"]', 'STRING') as BU_NAME,
    try_variant_get(JSONFIELD, '$["MACHINE_ID"]', 'STRING') as MACHINE_ID,
    try_variant_get(JSONFIELD, '$["MACHINE_SN"]', 'STRING') as MACHINE_SN,
    try_variant_get(JSONFIELD, '$["PARENT_SN"]', 'STRING') as PARENT_SN,
    try_variant_get(JSONFIELD, '$["CUSTOMER_TOOL_ID"]', 'STRING') as CUSTOMER_TOOL_ID,
    try_variant_get(JSONFIELD, '$["MODEL_NAME"]', 'STRING') as MODEL_NAME,
    try_variant_get(JSONFIELD, '$["MACHINE_WARRANTY_STATUS"]', 'STRING') as MACHINE_WARRANTY_STATUS,
    try_variant_get(JSONFIELD, '$["SYSTEM_NAME"]', 'STRING') as SYSTEM_NAME,
    try_variant_get(JSONFIELD, '$["PROCESS_NAME"]', 'STRING') as PROCESS_NAME,
    try_variant_get(JSONFIELD, '$["WAFER_SIZE"]', 'STRING') as WAFER_SIZE,
    try_variant_get(JSONFIELD, '$["SWLH_MODEL"]', 'STRING') as SWLH_MODEL,
    try_variant_get(JSONFIELD, '$["POSITION"]', 'STRING') as POSITION,
    try_variant_get(JSONFIELD, '$["REGION_NAME"]', 'STRING') as REGION_NAME,
    try_variant_get(JSONFIELD, '$["SUBSIDIARY_NAME"]', 'STRING') as SUBSIDIARY_NAME,
    _FILEDATE
    FROM {{ source('WISDOM','WISDOM_ES_MAC_US') }}
    WHERE _FILEDATE = (
    SELECT MAX(RUN_TIME)
    FROM {{ source('WISDOM', 'CONTROLTABLE') }}
    WHERE TABLE_NAME = 'V_ES_MAC_US'
)
    
    ),

transform_data as 
(
    SELECT
        _FILEDATE as _FILEDATE,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
            LOCAL_FE_STATION as LOCAL_FE_STATION,
        CUSTOMER_CODE as CUSTOMER_CODE,
        COMPANY_NAME as COMPANY_NAME,
        LOCATION_NAME as LOCATION_NAME,
        CUSTOMER_CODE_9 as CUSTOMER_CODE_9,
        SALES_STATION as SALES_STATION,
        BU_NAME as BU_NAME,
        MACHINE_ID as MACHINE_ID,
        MACHINE_SN as MACHINE_SN,
        PARENT_SN as PARENT_SN,
        CUSTOMER_TOOL_ID as CUSTOMER_TOOL_ID,
        MODEL_NAME as MODEL_NAME,
        MACHINE_WARRANTY_STATUS as MACHINE_WARRANTY_STATUS,
        SYSTEM_NAME as SYSTEM_NAME,
        PROCESS_NAME as PROCESS_NAME,
        WAFER_SIZE as WAFER_SIZE,
        SWLH_MODEL as SWLH_MODEL,
        POSITION as POSITION,
        REGION_NAME as REGION_NAME,
        SUBSIDIARY_NAME as SUBSIDIARY_NAME
    FROM source_data 
),
type_data as 
(
    SELECT
        _FILEDATE,
        AUDIT_LOG_ID,
        _ROW_HASH,
        LOCAL_FE_STATION,
        CUSTOMER_CODE,
        COMPANY_NAME,
        LOCATION_NAME,
        CUSTOMER_CODE_9,
        SALES_STATION,
        BU_NAME,
        CAST(MACHINE_ID AS NUMBER(38,0)) AS MACHINE_ID,
        MACHINE_SN,
        PARENT_SN,
        CUSTOMER_TOOL_ID,
        MODEL_NAME,
        MACHINE_WARRANTY_STATUS,
        SYSTEM_NAME,
        PROCESS_NAME,
        WAFER_SIZE,
        SWLH_MODEL,
        POSITION,
        REGION_NAME,
        SUBSIDIARY_NAME
    FROM transform_data 
)
select * from type_data