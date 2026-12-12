/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Sources\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-Carma\REQUESTSALES__CARMA_REQUESTSALES.SQL 
-newFile C:\Sources\Repos\EnterpriseCloud\dbt\lz_to_ods\models\carma\REQUEST_SALES.SQL 
-materialized incremental
-alias REQUEST_SALES 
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
    alias='CARMA_REQUEST_SALES',
    unique_key = ['REQ_SALE_ID']
) }}


with source_data as 
(
    SELECT 
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["req_sale_id"]', 'DECIMAL(38,9)') AS req_sale_id, 
         try_variant_get(JSONFIELD, '$["rma_id"]', 'DECIMAL(38,9)') AS rma_id, 
         try_variant_get(JSONFIELD, '$["is_cus_direct_requested"]', 'DECIMAL(38,9)') AS is_cus_direct_requested, 
         try_variant_get(JSONFIELD, '$["receiving_expired"]', 'DECIMAL(38,9)') AS receiving_expired, 
         try_variant_get(JSONFIELD, '$["baan_fab_id"]', 'STRING')  AS baan_fab_id, 
         try_variant_get(JSONFIELD, '$["cust_descr"]', 'STRING')  AS cust_descr, 
         try_variant_get(JSONFIELD, '$["damage_liability_disp_id"]', 'DECIMAL(38,9)') AS damage_liability_disp_id, 
         try_variant_get(JSONFIELD, '$["bu_must_auth_return"]', 'DECIMAL(38,9)') AS bu_must_auth_return, 
         try_variant_get(JSONFIELD, '$["bu_auth_return"]', 'DECIMAL(38,9)') AS bu_auth_return, 
         try_variant_get(JSONFIELD, '$["will_customer_pay_damaged"]', 'DECIMAL(38,9)') AS will_customer_pay_damaged, 
         try_variant_get(JSONFIELD, '$["in_transit_shipstamp_id"]', 'DECIMAL(38,9)') AS in_transit_shipstamp_id, 
         try_variant_get(JSONFIELD, '$["emp_primary_comments"]', 'STRING')  AS emp_primary_comments, 
         try_variant_get(JSONFIELD, '$["emp_secondary_comments"]', 'STRING')  AS emp_secondary_comments, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["inactive_dt"]', 'STRING') ,'/Date()/')) AS inactive_dt, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["created_dt"]', 'STRING') ,'/Date()/')) AS created_dt, 
         try_variant_get(JSONFIELD, '$["active"]', 'DECIMAL(38,9)') AS active  
        FROM {{ source("CARMA", "REQUEST_SALES") }} as s
        WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source("CARMA", "REQUEST_SALES") }} as c 
                                                where s.try_variant_get(JSONFIELD, '$["req_sale_id"]', 'DECIMAL(38,9)') = c.try_variant_get(JSONFIELD, '$["req_sale_id"]', 'DECIMAL(38,9)')) 
        )
,transform_data as
(
    SELECT 
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        source_data.REQ_SALE_ID AS REQ_SALE_ID, 
        source_data.RMA_ID AS RMA_ID, 
        source_data.IS_CUS_DIRECT_REQUESTED AS IS_CUS_DIRECT_REQUESTED, 
        source_data.RECEIVING_EXPIRED AS RECEIVING_EXPIRED, 
        source_data.BAAN_FAB_ID AS BAAN_FAB_ID, 
        source_data.CUST_DESCR AS CUST_DESCR, 
        source_data.DAMAGE_LIABILITY_DISP_ID AS DAMAGE_LIABILITY_DISP_ID, 
        source_data.BU_MUST_AUTH_RETURN AS BU_MUST_AUTH_RETURN, 
        source_data.BU_AUTH_RETURN AS BU_AUTH_RETURN, 
        source_data.WILL_CUSTOMER_PAY_DAMAGED AS WILL_CUSTOMER_PAY_DAMAGED, 
        source_data.IN_TRANSIT_SHIPSTAMP_ID AS IN_TRANSIT_SHIPSTAMP_ID, 
        source_data.EMP_PRIMARY_COMMENTS AS EMP_PRIMARY_COMMENTS, 
        source_data.EMP_SECONDARY_COMMENTS AS EMP_SECONDARY_COMMENTS, 
        source_data.INACTIVE_DT AS INACTIVE_DT, 
        source_data.CREATED_DT AS CREATED_DT, 
        source_data.ACTIVE AS ACTIVE
        FROM source_data
        )
,type_data as 
(
    select
        CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        CAST(_AUDIT_LOG_ID as VARCHAR(128)) as _AUDIT_LOG_ID,
        CAST(_ROW_HASH as VARCHAR(128)) as _ROW_HASH,
        cast(REQ_SALE_ID as NUMBER(38,0)) as REQ_SALE_ID,
        cast(RMA_ID as NUMBER(38,0)) as RMA_ID,
        cast(IS_CUS_DIRECT_REQUESTED as NUMBER(38,0)) as IS_CUS_DIRECT_REQUESTED,
        cast(RECEIVING_EXPIRED as NUMBER(38,0)) as RECEIVING_EXPIRED,
        cast(BAAN_FAB_ID as VARCHAR(16777216)) as BAAN_FAB_ID,
        cast(CUST_DESCR as VARCHAR(16777216)) as CUST_DESCR,
        cast(DAMAGE_LIABILITY_DISP_ID as NUMBER(38,0)) as DAMAGE_LIABILITY_DISP_ID,
        cast(BU_MUST_AUTH_RETURN as NUMBER(38,0)) as BU_MUST_AUTH_RETURN,
        cast(BU_AUTH_RETURN as NUMBER(38,0)) as BU_AUTH_RETURN,
        cast(WILL_CUSTOMER_PAY_DAMAGED as NUMBER(38,0)) as WILL_CUSTOMER_PAY_DAMAGED,
        cast(IN_TRANSIT_SHIPSTAMP_ID as NUMBER(38,0)) as IN_TRANSIT_SHIPSTAMP_ID,
        cast(EMP_PRIMARY_COMMENTS as VARCHAR(16777216)) as EMP_PRIMARY_COMMENTS,
        cast(EMP_SECONDARY_COMMENTS as VARCHAR(16777216)) as EMP_SECONDARY_COMMENTS,
        cast(INACTIVE_DT as TIMESTAMP_NTZ) as INACTIVE_DT,
        cast(CREATED_DT as TIMESTAMP_NTZ) as CREATED_DT,
        cast(ACTIVE as NUMBER(38,0)) as ACTIVE
    from transform_data
    )
select * from type_data