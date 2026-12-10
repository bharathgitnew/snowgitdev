/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\Paid_Service_SO_Request__MDM_Paid_SO_Request.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\Paid_Service_SO_Request.SQL 
-materialized incremental
-alias Paid_Service_SO_Request 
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
    alias='Paid_Service_SO_Request',
    unique_key = []
) }}


with source_data as 
(
    SELECT 
        try_variant_get(JSONFIELD, '$["SORequest Date"]', 'STRING') AS SORequest_Date, 
        try_variant_get(JSONFIELD, '$["SO #"]', 'STRING') AS SO_Number, 
        try_variant_get(JSONFIELD, '$["Requestor"]', 'STRING') AS Requestor, 
        try_variant_get(JSONFIELD, '$["Customer Fab 2:Customer Group"]', 'STRING') AS Customer_Fab_2_Customer_Group, 
        try_variant_get(JSONFIELD, '$["Customer Fab 2:Office"]', 'STRING') AS Customer_Fab_2_Office, 
        try_variant_get(JSONFIELD, '$["Fab"]', 'STRING') AS Fab, 
        try_variant_get(JSONFIELD, '$["BU"]', 'STRING') AS BU, 
        try_variant_get(JSONFIELD, '$["PONumber"]', 'STRING') AS PONumber, 
        try_variant_get(JSONFIELD, '$["Quote Number"]', 'STRING') AS Quote_Number, 
        try_variant_get(JSONFIELD, '$["Customer Fab 2"]', 'STRING') AS Customer_Fab_2, 
        try_variant_get(JSONFIELD, '$["Est Hours"]', 'DECIMAL(38,9)') AS Est_Hours, 
        try_variant_get(JSONFIELD, '$["SOStart"]', 'STRING') AS SOStart, 
        try_variant_get(JSONFIELD, '$["SOEnd"]', 'STRING') AS SOEnd, 
        try_variant_get(JSONFIELD, '$["Business"]', 'STRING') AS Business, 
        try_variant_get(JSONFIELD, '$["Service Type"]', 'STRING') AS Service_Type, 
        try_variant_get(JSONFIELD, '$["Description"]', 'STRING') AS Description, 
        try_variant_get(JSONFIELD, '$["SN"]', 'STRING') AS SN, 
        try_variant_get(JSONFIELD, '$["Credit Check"]', 'STRING') AS Credit_Check, 
        try_variant_get(JSONFIELD, '$["Decom"]', 'STRING') AS Decom, 
        try_variant_get(JSONFIELD, '$["Request Comments"]', 'STRING') AS Request_Comments, 
        try_variant_get(JSONFIELD, '$["SIG Comments"]', 'STRING') AS SIG_Comments, 
        try_variant_get(JSONFIELD, '$["Updates from Field"]', 'STRING') AS Updates_From_Field, 
        try_variant_get(JSONFIELD, '$["SIG Notes to Field"]', 'STRING') AS SIG_Notes_To_Field, 
        try_variant_get(JSONFIELD, '$["Total TSRAmount Input"]', 'DECIMAL(38,9)') AS Total_TSRAmount_Input, 
        try_variant_get(JSONFIELD, '$["Attachment Added"]', 'STRING') AS Attachment_Added, 
        try_variant_get(JSONFIELD, '$["Invoicing Status"]', 'STRING') AS Invoicing_Status, 
        try_variant_get(JSONFIELD, '$["TSR Amt"]', 'STRING') AS TSR_Amt, 
        try_variant_get(JSONFIELD, '$["Config"]', 'STRING') AS Config, 
        try_variant_get(JSONFIELD, '$["Table Refresh Date"]', 'STRING') AS Table_Refresh_Date 
        FROM {{ source('MDM', 'PAID_SERVICE_SO_REQUEST') }} 
	WHERE 1=2
)
/* Adding false filter to the model so that we can enable it for DBT Project Consolidation, related to changes in k-card 34754 */
,transform_data as
(
    SELECT 
        '{{ invocation_id }}' AS _AUDIT_LOG_ID, 
        SHA2('hash_me') as _ROW_HASH,
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.SOREQUEST_DATE , '/Date(' , '' ) , ')/' , '' ) ) AS SORequest_Date, 
        source_data.SO_NUMBER AS SO_Number, 
        source_data.REQUESTOR AS Requestor, 
        source_data.CUSTOMER_FAB_2_CUSTOMER_GROUP AS Customer_Fab_2_Customer_Group, 
        source_data.CUSTOMER_FAB_2_OFFICE AS Customer_Fab_2_Office, 
        source_data.FAB AS Fab, 
        source_data.BU AS BU, 
        source_data.PONUMBER AS PONumber, 
        source_data.QUOTE_NUMBER AS Quote_Number, 
        source_data.CUSTOMER_FAB_2 AS Customer_Fab_2, 
        source_data.EST_HOURS AS Est_Hours, 
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.SOSTART , '/Date(' , '' ) , ')/' , '' ) ) AS SOStart, 
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.SOEND , '/Date(' , '' ) , ')/' , '' ) ) AS SOEnd, 
        source_data.BUSINESS AS Business, 
        source_data.SERVICE_TYPE AS Service_Type, 
        source_data.DESCRIPTION AS Description, 
        source_data.SN AS SN, 
        source_data.CREDIT_CHECK AS Credit_Check, 
        source_data.DECOM AS Decom, 
        source_data.REQUEST_COMMENTS AS Request_Comments, 
        source_data.SIG_COMMENTS AS SIG_Comments, 
        source_data.UPDATES_FROM_FIELD AS Updates_From_Field, 
        source_data.SIG_NOTES_TO_FIELD AS SIG_Notes_To_Field, 
        source_data.TOTAL_TSRAMOUNT_INPUT AS Total_TSRAmount_Input, 
        source_data.ATTACHMENT_ADDED AS Attachment_Added, 
        source_data.INVOICING_STATUS AS Invoicing_Status, 
        source_data.TSR_AMT AS TSR_Amt, 
        source_data.CONFIG AS Config, 
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.TABLE_REFRESH_DATE , '/Date(' , '' ) , ')/' , '' ) ) AS Table_Refresh_Date
        FROM source_data
        )
,type_data as 
(
    select
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        cast(SOREQUEST_DATE as TIMESTAMP_NTZ) as SOREQUEST_DATE,
         SO_NUMBER,
         REQUESTOR,
         CUSTOMER_FAB_2_CUSTOMER_GROUP,
         CUSTOMER_FAB_2_OFFICE,
         FAB,
         BU,
         PONUMBER,
         QUOTE_NUMBER,
         CUSTOMER_FAB_2,
        cast(EST_HOURS as NUMBER(38,10)) as EST_HOURS,
        cast(SOSTART as TIMESTAMP_NTZ) as SOSTART,
        cast(SOEND as TIMESTAMP_NTZ) as SOEND,
         BUSINESS,
         SERVICE_TYPE,
         DESCRIPTION,
         SN,
         CREDIT_CHECK,
         DECOM,
         REQUEST_COMMENTS,
         SIG_COMMENTS,
         UPDATES_FROM_FIELD,
         SIG_NOTES_TO_FIELD,
        cast(TOTAL_TSRAMOUNT_INPUT as NUMBER(38,10)) as TOTAL_TSRAMOUNT_INPUT,
         ATTACHMENT_ADDED,
         INVOICING_STATUS,
         TSR_AMT,
         CONFIG,
        cast(TABLE_REFRESH_DATE as TIMESTAMP_NTZ) as TABLE_REFRESH_DATE
    from transform_data
    )
select * from type_data