/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\Paid_Service_Customer_PO__MDM_Paid_Customer_PO.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\Paid_Service_Customer_PO.SQL 
-materialized incremental
-alias Paid_Service_Customer_PO 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema MDM
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/17/2022 7:25:00 PM
***********************************/
{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    alias='Paid_Service_Customer_PO',
    unique_key = []
) }}


with source_data as 
(
    SELECT 
        try_variant_get(JSONFIELD, '$["PO Number 2"]', 'STRING') AS PO_Number_2, 
        try_variant_get(JSONFIELD, '$["PO Number 2:SO #"]', 'STRING') AS PO_Number_2_SO_Number, 
        try_variant_get(JSONFIELD, '$["PO Number"]', 'STRING') AS PO_Number, 
        try_variant_get(JSONFIELD, '$["Customer Group"]', 'STRING') AS Customer_Group, 
        try_variant_get(JSONFIELD, '$["Fab 2:Parent Customer Name"]', 'STRING') AS Fab_2_Parent_Customer_Name, 
        try_variant_get(JSONFIELD, '$["Business Issuing PO"]', 'STRING') AS Business_Issuing_PO, 
        try_variant_get(JSONFIELD, '$["Work Start"]', 'STRING') AS Work_Start, 
        try_variant_get(JSONFIELD, '$["Planned End Date"]', 'STRING') AS Planned_End_Date, 
        try_variant_get(JSONFIELD, '$["BU"]', 'STRING') AS BU, 
        try_variant_get(JSONFIELD, '$["Fab"]', 'STRING') AS Fab, 
        try_variant_get(JSONFIELD, '$["Config"]', 'STRING') AS Config, 
        try_variant_get(JSONFIELD, '$["Site Supervisor"]', 'STRING') AS Site_Supervisor, 
        try_variant_get(JSONFIELD, '$["PO Amount"]', 'STRING') AS PO_Amount, 
        try_variant_get(JSONFIELD, '$["PO Amt Calculated"]', 'DECIMAL(38,9)') AS PO_Amt_Calculated, 
        try_variant_get(JSONFIELD, '$["Received Date"]', 'STRING') AS Received_Date, 
        try_variant_get(JSONFIELD, '$["PO Type"]', 'STRING') AS PO_Type, 
        try_variant_get(JSONFIELD, '$["PO Status"]', 'STRING') AS PO_Status, 
        try_variant_get(JSONFIELD, '$["Quote"]', 'STRING') AS Quote, 
        try_variant_get(JSONFIELD, '$["PO Description"]', 'STRING') AS PO_Description, 
        try_variant_get(JSONFIELD, '$["Correct Payment Terms"]', 'STRING') AS Correct_Payment_Terms, 
        try_variant_get(JSONFIELD, '$["Issued to TEA"]', 'STRING') AS Issued_To_TEA, 
        try_variant_get(JSONFIELD, '$["SIG Comments"]', 'STRING') AS SIG_Comments, 
        try_variant_get(JSONFIELD, '$["Table Refresh Date"]', 'STRING') AS Table_Refresh_Date 
        FROM {{ source('MDM', 'PAID_SERVICE_CUSTOMER_PO') }} 
	WHERE 1=2
)
/* Adding false filter to the model so that we can enable it for DBT Project Consolidation, related to changes in k-card 34754 */
,transform_data as
(
    SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID, 
        SHA2('hash_me') as _ROW_HASH,
        source_data.PO_NUMBER_2 AS PO_Number_2, 
        source_data.PO_NUMBER_2_SO_NUMBER AS PO_Number_2_SO_Number, 
        source_data.PO_NUMBER AS PO_Number, 
        source_data.CUSTOMER_GROUP AS Customer_Group, 
        source_data.FAB_2_PARENT_CUSTOMER_NAME AS Fab_2_Parent_Customer_Name, 
        source_data.BUSINESS_ISSUING_PO AS Business_Issuing_PO, 
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.WORK_START , '/Date(' , '' ) , ')/' , '' ) ) AS Work_Start, 
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.PLANNED_END_DATE , '/Date(' , '' ) , ')/' , '' ) ) AS Planned_End_Date, 
        source_data.BU AS BU, 
        source_data.FAB AS Fab, 
        source_data.CONFIG AS Config, 
        source_data.SITE_SUPERVISOR AS Site_Supervisor, 
        source_data.PO_AMOUNT AS PO_Amount, 
        source_data.PO_AMT_CALCULATED AS PO_Amt_Calculated, 
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.RECEIVED_DATE , '/Date(' , '' ) , ')/' , '' ) ) AS Received_Date, 
        source_data.PO_TYPE AS PO_Type, 
        source_data.PO_STATUS AS PO_Status, 
        source_data.QUOTE AS Quote, 
        source_data.PO_DESCRIPTION AS PO_Description, 
        source_data.CORRECT_PAYMENT_TERMS AS Correct_Payment_Terms, 
        source_data.ISSUED_TO_TEA AS Issued_To_TEA, 
        source_data.SIG_COMMENTS AS SIG_Comments, 
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.TABLE_REFRESH_DATE , '/Date(' , '' ) , ')/' , '' ) ) AS Table_Refresh_Date
        FROM source_data
        )
,type_data as 
(
    select
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
         PO_NUMBER_2,
         PO_NUMBER_2_SO_NUMBER,
         PO_NUMBER,
         CUSTOMER_GROUP,
         FAB_2_PARENT_CUSTOMER_NAME,
         BUSINESS_ISSUING_PO,
        cast(WORK_START as TIMESTAMP_NTZ) as WORK_START,
        cast(PLANNED_END_DATE as TIMESTAMP_NTZ) as PLANNED_END_DATE,
         BU,
         FAB,
         CONFIG,
         SITE_SUPERVISOR,
         PO_AMOUNT,
        cast(PO_AMT_CALCULATED as NUMBER(38,10)) as PO_AMT_CALCULATED,
        cast(RECEIVED_DATE as TIMESTAMP_NTZ) as RECEIVED_DATE,
         PO_TYPE,
         PO_STATUS,
         QUOTE,
         PO_DESCRIPTION,
         CORRECT_PAYMENT_TERMS,
         ISSUED_TO_TEA,
         SIG_COMMENTS,
        cast(TABLE_REFRESH_DATE as TIMESTAMP_NTZ) as TABLE_REFRESH_DATE
    from transform_data
    )
select * from type_data