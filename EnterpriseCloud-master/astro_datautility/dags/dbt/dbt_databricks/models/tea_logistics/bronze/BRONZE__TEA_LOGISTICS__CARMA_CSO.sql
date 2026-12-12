/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Sources\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-Carma\CSO__CARMA_CSO.SQL 
-newFile C:\Sources\Repos\EnterpriseCloud\dbt\lz_to_ods\models\carma\CSO.SQL 
-materialized incremental
-alias CSO 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema CARMA
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/10/2022 2:23:23 PM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='CARMA_CSO',
    unique_key = ['CSO_ID']
) }}


with source_data as 
(
    SELECT
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["cso_id"]', 'DECIMAL(38,9)') AS cso_id, 
         try_variant_get(JSONFIELD, '$["orig_service_order_nbr"]', 'STRING')  AS orig_service_order_nbr, 
         try_variant_get(JSONFIELD, '$["orig_ncdr_nbr"]', 'STRING')  AS orig_ncdr_nbr, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["final_allowed_consumption_dt"]', 'STRING') ,'/Date()/')) AS final_allowed_consumption_dt, 
         try_variant_get(JSONFIELD, '$["all_cso_lines_complete"]', 'DECIMAL(38,9)') AS all_cso_lines_complete, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["completed_in_baan_dt"]', 'STRING') ,'/Date()/')) AS completed_in_baan_dt, 
         try_variant_get(JSONFIELD, '$["completed_in_baan_user_id"]', 'STRING')  AS completed_in_baan_user_id, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["assist_request_dt"]', 'STRING') ,'/Date()/')) AS assist_request_dt, 
         try_variant_get(JSONFIELD, '$["assist_request_by_user_id"]', 'STRING')  AS assist_request_by_user_id, 
         try_variant_get(JSONFIELD, '$["assist_request_cmts"]', 'STRING')  AS assist_request_cmts, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["created_dt"]', 'STRING') ,'/Date()/')) AS created_dt, 
         try_variant_get(JSONFIELD, '$["created_user_id"]', 'STRING')  AS created_user_id, 
         try_variant_get(JSONFIELD, '$["created_role_id"]', 'STRING')  AS created_role_id, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["first_rma_gen_dt"]', 'STRING') ,'/Date()/')) AS first_rma_gen_dt, 
         try_variant_get(JSONFIELD, '$["first_rma_gen_user_id"]', 'STRING')  AS first_rma_gen_user_id, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["last_updated_dt"]', 'STRING') ,'/Date()/')) AS last_updated_dt, 
         try_variant_get(JSONFIELD, '$["last_updated_user_id"]', 'STRING')  AS last_updated_user_id, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["inactive_dt"]', 'STRING') ,'/Date()/')) AS inactive_dt, 
         try_variant_get(JSONFIELD, '$["inactive_user_id"]', 'STRING')  AS inactive_user_id, 
         try_variant_get(JSONFIELD, '$["active"]', 'DECIMAL(38,9)') AS active  
        FROM {{ source("CARMA", "CSO") }} as s  
        WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source("CARMA", "CSO") }} as c 
                                                where s.try_variant_get(JSONFIELD, '$["cso_id"]', 'DECIMAL(38,9)') = c.try_variant_get(JSONFIELD, '$["cso_id"]', 'DECIMAL(38,9)')) 
        )
,transform_data as
(
    SELECT 
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        source_data.CSO_ID AS CSO_ID, 
        source_data.ORIG_SERVICE_ORDER_NBR AS ORIG_SERVICE_ORDER_NBR, 
        source_data.ORIG_NCDR_NBR AS ORIG_NCDR_NBR, 
        source_data.FINAL_ALLOWED_CONSUMPTION_DT AS FINAL_ALLOWED_CONSUMPTION_DT, 
        source_data.ALL_CSO_LINES_COMPLETE AS ALL_CSO_LINES_COMPLETE, 
        source_data.COMPLETED_IN_BAAN_DT AS COMPLETED_IN_BAAN_DT, 
        source_data.COMPLETED_IN_BAAN_USER_ID AS COMPLETED_IN_BAAN_USER_ID, 
        source_data.ASSIST_REQUEST_DT AS ASSIST_REQUEST_DT, 
        source_data.ASSIST_REQUEST_BY_USER_ID AS ASSIST_REQUEST_BY_USER_ID, 
        source_data.ASSIST_REQUEST_CMTS AS ASSIST_REQUEST_CMTS, 
        source_data.CREATED_DT AS CREATED_DT, 
        source_data.CREATED_USER_ID AS CREATED_USER_ID, 
        source_data.CREATED_ROLE_ID AS CREATED_ROLE_ID, 
        source_data.FIRST_RMA_GEN_DT AS FIRST_RMA_GEN_DT, 
        source_data.FIRST_RMA_GEN_USER_ID AS FIRST_RMA_GEN_USER_ID, 
        source_data.LAST_UPDATED_DT AS LAST_UPDATED_DT, 
        source_data.LAST_UPDATED_USER_ID AS LAST_UPDATED_USER_ID, 
        source_data.INACTIVE_DT AS INACTIVE_DT, 
        source_data.INACTIVE_USER_ID AS INACTIVE_USER_ID, 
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
        cast(CSO_ID as NUMBER(38,0)) as CSO_ID,
        cast(ORIG_SERVICE_ORDER_NBR as VARCHAR(16777216)) as ORIG_SERVICE_ORDER_NBR,
        cast(ORIG_NCDR_NBR as VARCHAR(16777216)) as ORIG_NCDR_NBR,
        cast(FINAL_ALLOWED_CONSUMPTION_DT as TIMESTAMP_NTZ) as FINAL_ALLOWED_CONSUMPTION_DT,
        cast(ALL_CSO_LINES_COMPLETE as NUMBER(38,0)) as ALL_CSO_LINES_COMPLETE,
        cast(COMPLETED_IN_BAAN_DT as TIMESTAMP_NTZ) as COMPLETED_IN_BAAN_DT,
        cast(COMPLETED_IN_BAAN_USER_ID as VARCHAR(16777216)) as COMPLETED_IN_BAAN_USER_ID,
        cast(ASSIST_REQUEST_DT as TIMESTAMP_NTZ) as ASSIST_REQUEST_DT,
        cast(ASSIST_REQUEST_BY_USER_ID as VARCHAR(16777216)) as ASSIST_REQUEST_BY_USER_ID,
        cast(ASSIST_REQUEST_CMTS as VARCHAR(16777216)) as ASSIST_REQUEST_CMTS,
        cast(CREATED_DT as TIMESTAMP_NTZ) as CREATED_DT,
        cast(CREATED_USER_ID as VARCHAR(16777216)) as CREATED_USER_ID,
        cast(CREATED_ROLE_ID as VARCHAR(16777216)) as CREATED_ROLE_ID,
        cast(FIRST_RMA_GEN_DT as TIMESTAMP_NTZ) as FIRST_RMA_GEN_DT,
        cast(FIRST_RMA_GEN_USER_ID as VARCHAR(16777216)) as FIRST_RMA_GEN_USER_ID,
        cast(LAST_UPDATED_DT as TIMESTAMP_NTZ) as LAST_UPDATED_DT,
        cast(LAST_UPDATED_USER_ID as VARCHAR(16777216)) as LAST_UPDATED_USER_ID,
        cast(INACTIVE_DT as TIMESTAMP_NTZ) as INACTIVE_DT,
        cast(INACTIVE_USER_ID as VARCHAR(16777216)) as INACTIVE_USER_ID,
        cast(ACTIVE as NUMBER(38,0)) as ACTIVE
    from transform_data
    )
select * from type_data