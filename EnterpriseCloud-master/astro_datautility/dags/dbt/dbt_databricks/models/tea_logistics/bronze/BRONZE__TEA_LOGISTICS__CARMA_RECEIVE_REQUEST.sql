/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Sources\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-Carma\RECEIVEREQUEST__CARMA_RECEIVEREQUEST.SQL 
-newFile C:\Sources\Repos\EnterpriseCloud\dbt\lz_to_ods\models\carma\RECEIVE_REQUEST.SQL 
-materialized incremental
-alias RECEIVE_REQUEST 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema CARMA
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/10/2022 2:23:24 PM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='CARMA_RECEIVE_REQUEST',
    unique_key = ['RECEIVE_REQUEST_ID']
) }}


with source_data as 
(
    SELECT 
        _FILEDATE,
        _FILENAME,
        try_variant_get(JSONFIELD, '$["receive_request_id"]', 'DECIMAL(38,9)') AS receive_request_id, 
         try_variant_get(JSONFIELD, '$["rma_id"]', 'DECIMAL(38,9)') AS rma_id, 
         try_variant_get(JSONFIELD, '$["qty_received"]', 'DECIMAL(38,9)') AS qty_received, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["received_dt"]', 'STRING') ,'/Date()/')) AS received_dt, 
         try_variant_get(JSONFIELD, '$["damaged_in_transit"]', 'DECIMAL(38,9)') AS damaged_in_transit, 
         try_variant_get(JSONFIELD, '$["rma_overage_accepted"]', 'DECIMAL(38,9)') AS rma_overage_accepted, 
         try_variant_get(JSONFIELD, '$["qty_overage"]', 'DECIMAL(38,9)') AS qty_overage, 
         try_variant_get(JSONFIELD, '$["damaged_further_in_transit"]', 'DECIMAL(38,9)') AS damaged_further_in_transit, 
         try_variant_get(JSONFIELD, '$["inbound_shipping_carrier"]', 'STRING')  AS inbound_shipping_carrier, 
         try_variant_get(JSONFIELD, '$["inbound_tracking_nbr"]', 'STRING')  AS inbound_tracking_nbr, 
         try_variant_get(JSONFIELD, '$["has_part_been_received"]', 'DECIMAL(38,9)') AS has_part_been_received, 
         try_variant_get(JSONFIELD, '$["has_part_been_expired"]', 'DECIMAL(38,9)') AS has_part_been_expired, 
         try_variant_get(JSONFIELD, '$["has_refused_delivery"]', 'DECIMAL(38,9)') AS has_refused_delivery, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["inactive_dt"]', 'STRING') ,'/Date()/')) AS inactive_dt, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["created_dt"]', 'STRING') ,'/Date()/')) AS created_dt, 
         try_variant_get(JSONFIELD, '$["active"]', 'DECIMAL(38,9)') AS active, 
         try_variant_get(JSONFIELD, '$["receiving_users_action"]', 'DECIMAL(38,9)') AS receiving_users_action, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["reopen_dt"]', 'STRING') ,'/Date()/')) AS reopen_dt, 
         try_variant_get(JSONFIELD, '$["reopen_user_id"]', 'STRING')  AS reopen_user_id  
        FROM {{ source("CARMA", "RECEIVE_REQUEST") }} as s
        WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source("CARMA", "RECEIVE_REQUEST") }} as c 
                                                where s.try_variant_get(JSONFIELD, '$["receive_request_id"]', 'DECIMAL(38,9)')  = c.try_variant_get(JSONFIELD, '$["receive_request_id"]', 'DECIMAL(38,9)') ) 
        )
,transform_data as
(
    SELECT 
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        source_data.RECEIVE_REQUEST_ID AS RECEIVE_REQUEST_ID, 
        source_data.RMA_ID AS RMA_ID, 
        source_data.QTY_RECEIVED AS QTY_RECEIVED, 
        source_data.RECEIVED_DT AS RECEIVED_DT, 
        source_data.DAMAGED_IN_TRANSIT AS DAMAGED_IN_TRANSIT, 
        source_data.RMA_OVERAGE_ACCEPTED AS RMA_OVERAGE_ACCEPTED, 
        source_data.QTY_OVERAGE AS QTY_OVERAGE, 
        source_data.DAMAGED_FURTHER_IN_TRANSIT AS DAMAGED_FURTHER_IN_TRANSIT, 
        source_data.INBOUND_SHIPPING_CARRIER AS INBOUND_SHIPPING_CARRIER, 
        source_data.INBOUND_TRACKING_NBR AS INBOUND_TRACKING_NBR, 
        source_data.HAS_PART_BEEN_RECEIVED AS HAS_PART_BEEN_RECEIVED, 
        source_data.HAS_PART_BEEN_EXPIRED AS HAS_PART_BEEN_EXPIRED, 
        source_data.HAS_REFUSED_DELIVERY AS HAS_REFUSED_DELIVERY, 
        source_data.INACTIVE_DT AS INACTIVE_DT, 
        source_data.CREATED_DT AS CREATED_DT, 
        source_data.ACTIVE AS ACTIVE, 
        source_data.RECEIVING_USERS_ACTION AS RECEIVING_USERS_ACTION, 
        source_data.REOPEN_DT AS REOPEN_DT, 
        source_data.REOPEN_USER_ID AS REOPEN_USER_ID
        FROM source_data
        )
,type_data as 
(
    select
        CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        CAST(_AUDIT_LOG_ID as VARCHAR(128)) as _AUDIT_LOG_ID,
        CAST(_ROW_HASH as VARCHAR(128)) as _ROW_HASH,
        cast(RECEIVE_REQUEST_ID as NUMBER(38,0)) as RECEIVE_REQUEST_ID,
        cast(RMA_ID as NUMBER(38,0)) as RMA_ID,
        cast(QTY_RECEIVED as NUMBER(38,0)) as QTY_RECEIVED,
        cast(RECEIVED_DT as TIMESTAMP_NTZ) as RECEIVED_DT,
        cast(DAMAGED_IN_TRANSIT as NUMBER(38,0)) as DAMAGED_IN_TRANSIT,
        cast(RMA_OVERAGE_ACCEPTED as NUMBER(38,0)) as RMA_OVERAGE_ACCEPTED,
        cast(QTY_OVERAGE as NUMBER(38,0)) as QTY_OVERAGE,
        cast(DAMAGED_FURTHER_IN_TRANSIT as NUMBER(38,0)) as DAMAGED_FURTHER_IN_TRANSIT,
        cast(INBOUND_SHIPPING_CARRIER as VARCHAR(16777216)) as INBOUND_SHIPPING_CARRIER,
        cast(INBOUND_TRACKING_NBR as VARCHAR(16777216)) as INBOUND_TRACKING_NBR,
        cast(HAS_PART_BEEN_RECEIVED as NUMBER(38,0)) as HAS_PART_BEEN_RECEIVED,
        cast(HAS_PART_BEEN_EXPIRED as NUMBER(38,0)) as HAS_PART_BEEN_EXPIRED,
        cast(HAS_REFUSED_DELIVERY as NUMBER(38,0)) as HAS_REFUSED_DELIVERY,
        cast(INACTIVE_DT as TIMESTAMP_NTZ) as INACTIVE_DT,
        cast(CREATED_DT as TIMESTAMP_NTZ) as CREATED_DT,
        cast(ACTIVE as NUMBER(38,0)) as ACTIVE,
        cast(RECEIVING_USERS_ACTION as NUMBER(38,0)) as RECEIVING_USERS_ACTION,
        cast(REOPEN_DT as TIMESTAMP_NTZ) as REOPEN_DT,
        cast(REOPEN_USER_ID as VARCHAR(16777216)) as REOPEN_USER_ID
    from transform_data
    )
select * from type_data