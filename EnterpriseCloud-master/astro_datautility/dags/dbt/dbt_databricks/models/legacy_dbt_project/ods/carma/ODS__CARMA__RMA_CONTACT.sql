/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Sources\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-Carma\RMACONTACT__CARMA_RMACONTACT.SQL 
-newFile C:\Sources\Repos\EnterpriseCloud\dbt\lz_to_ods\models\carma\RMA_CONTACT.SQL 
-materialized incremental
-alias RMA_CONTACT 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema CARMA
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/10/2022 2:23:24 PM
***********************************/
{{ config(
    materialized='incremental',
    incremental_strategy='merge',
    alias='RMA_CONTACT',
    unique_key = ['RMA_CONTACT_ID']
) }}


with source_data as 
(
    SELECT try_variant_get(JSONFIELD, '$["rma_contact_id"]', 'DECIMAL(38,9)') AS rma_contact_id, 
         try_variant_get(JSONFIELD, '$["request_sales_id"]', 'DECIMAL(38,9)') AS request_sales_id, 
         try_variant_get(JSONFIELD, '$["rma_contact_type_id"]', 'DECIMAL(38,9)') AS rma_contact_type_id, 
         try_variant_get(JSONFIELD, '$["employee_id"]', 'STRING')  AS employee_id, 
         try_variant_get(JSONFIELD, '$["first_name"]', 'STRING')  AS first_name, 
         try_variant_get(JSONFIELD, '$["last_name"]', 'STRING')  AS last_name, 
         try_variant_get(JSONFIELD, '$["phone"]', 'STRING')  AS phone, 
         try_variant_get(JSONFIELD, '$["email"]', 'STRING')  AS email, 
         try_variant_get(JSONFIELD, '$["comments"]', 'STRING')  AS comments, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["inactive_dt"]', 'STRING') ,'/Date()/')) AS inactive_dt, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["created_dt"]', 'STRING') ,'/Date()/')) AS created_dt, 
         try_variant_get(JSONFIELD, '$["active"]', 'DECIMAL(38,9)') AS active  
        FROM {{ source("CARMA", "RMA_CONTACT") }}   as s
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("CARMA", "RMA_CONTACT") }} as c 
                                                where s.try_variant_get(JSONFIELD, '$["rma_contact_id"]', 'DECIMAL(38,9)') = c.try_variant_get(JSONFIELD, '$["rma_contact_id"]', 'DECIMAL(38,9)')) 
        )
,transform_data as
(
    SELECT 
        source_data.RMA_CONTACT_ID AS RMA_CONTACT_ID, 
        source_data.REQUEST_SALES_ID AS REQUEST_SALES_ID, 
        source_data.RMA_CONTACT_TYPE_ID AS RMA_CONTACT_TYPE_ID, 
        source_data.EMPLOYEE_ID AS EMPLOYEE_ID, 
        source_data.FIRST_NAME AS FIRST_NAME, 
        source_data.LAST_NAME AS LAST_NAME, 
        source_data.PHONE AS PHONE, 
        source_data.EMAIL AS EMAIL, 
        source_data.COMMENTS AS COMMENTS, 
        source_data.INACTIVE_DT AS INACTIVE_DT, 
        source_data.CREATED_DT AS CREATED_DT, 
        source_data.ACTIVE AS ACTIVE, 
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH -- Adds column to table on full refresh.  
        FROM source_data
        )
,type_data as 
(
    select
        cast(RMA_CONTACT_ID as NUMBER(38,0)) as RMA_CONTACT_ID,
        cast(REQUEST_SALES_ID as NUMBER(38,0)) as REQUEST_SALES_ID,
        cast(RMA_CONTACT_TYPE_ID as NUMBER(38,0)) as RMA_CONTACT_TYPE_ID,
        cast(EMPLOYEE_ID as VARCHAR(16777216)) as EMPLOYEE_ID,
        cast(FIRST_NAME as VARCHAR(16777216)) as FIRST_NAME,
        cast(LAST_NAME as VARCHAR(16777216)) as LAST_NAME,
        cast(PHONE as VARCHAR(16777216)) as PHONE,
        cast(EMAIL as VARCHAR(16777216)) as EMAIL,
        cast(COMMENTS as VARCHAR(16777216)) as COMMENTS,
        cast(INACTIVE_DT as TIMESTAMP_NTZ) as INACTIVE_DT,
        cast(CREATED_DT as TIMESTAMP_NTZ) as CREATED_DT,
        cast(ACTIVE as NUMBER(38,0)) as ACTIVE,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH
    from transform_data
    )
select * from type_data