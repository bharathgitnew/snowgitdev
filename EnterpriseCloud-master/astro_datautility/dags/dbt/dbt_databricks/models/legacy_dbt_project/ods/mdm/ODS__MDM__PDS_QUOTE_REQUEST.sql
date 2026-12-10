/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\PDS_Quote_Request__MDM_PDS_Quote_Request.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\PDS_Quote_Request.SQL 
-materialized incremental
-alias PDS_Quote_Request 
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
    alias='PDS_Quote_Request',
    unique_key = []
) }}


with source_data as 
(
    SELECT  
        try_variant_get(JSONFIELD, '$["Quote Number"]', 'STRING') AS Quote_Number, 
        try_variant_get(JSONFIELD, '$["Quote Status"]', 'STRING') AS Quote_Status, 
        try_variant_get(JSONFIELD, '$["Quote Date"]', 'STRING') AS Quote_Date, 
        try_variant_get(JSONFIELD, '$["Config"]', 'STRING') AS Config, 
        try_variant_get(JSONFIELD, '$["Config_old"]', 'STRING') AS Config_old, 
        try_variant_get(JSONFIELD, '$["Product Line"]', 'STRING') AS Product_Line, 
        try_variant_get(JSONFIELD, '$["Fab Location"]', 'STRING') AS Fab_Location, 
        try_variant_get(JSONFIELD, '$["PO Number"]', 'STRING') AS PO_Number, 
        try_variant_get(JSONFIELD, '$["Estimated Total"]', 'DECIMAL(38,9)') AS Estimated_Total, 
        try_variant_get(JSONFIELD, '$["Calc Estimated Total"]', 'DECIMAL(38,9)') AS Calc_Estimated_Total, 
        try_variant_get(JSONFIELD, '$["Requestor Name"]', 'STRING') AS Requestor_Name, 
        try_variant_get(JSONFIELD, '$["Customer"]', 'STRING') AS Customer, 
        try_variant_get(JSONFIELD, '$["Start"]', 'STRING') AS Start_Time, 
        try_variant_get(JSONFIELD, '$["End"]', 'STRING') AS End_Time, 
        try_variant_get(JSONFIELD, '$["Work Description"]', 'STRING') AS Work_Description, 
        try_variant_get(JSONFIELD, '$["Decommission"]', 'STRING') AS Decommission, 
        try_variant_get(JSONFIELD, '$["Status"]', 'STRING') AS Status, 
        try_variant_get(JSONFIELD, '$["Customer Group"]', 'STRING') AS Customer_Group, 
        try_variant_get(JSONFIELD, '$["Serial Number"]', 'STRING') AS Serial_Number, 
        try_variant_get(JSONFIELD, '$["Tool ID"]', 'STRING') AS Tool_ID, 
        try_variant_get(JSONFIELD, '$["Probability"]', 'STRING') AS Probability, 
        try_variant_get(JSONFIELD, '$["Table Refresh Date"]', 'STRING') AS Table_Refresh_Date 
        FROM {{ source("MDM", "PDS_QUOTE_REQUEST") }} 
        WHERE _FileDate = (SELECT MAX(_FileDate) FROM {{ source("MDM", "PDS_QUOTE_REQUEST") }}) 
        )
,transform_data as
(
    SELECT 
        source_data.QUOTE_NUMBER AS Quote_Number, 
        source_data.QUOTE_STATUS AS Quote_Status, 
        source_data.QUOTE_DATE AS Quote_Date, 
        source_data.CONFIG AS Config, 
        source_data.CONFIG_OLD AS Config_old, 
        source_data.PRODUCT_LINE AS Product_Line, 
        source_data.FAB_LOCATION AS Fab_Location, 
        source_data.PO_NUMBER AS PO_Number, 
        source_data.ESTIMATED_TOTAL AS Estimated_Total, 
        source_data.CALC_ESTIMATED_TOTAL AS Calc_Estimated_Total, 
        source_data.REQUESTOR_NAME AS Requestor_Name, 
        source_data.CUSTOMER AS Customer, 
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.START_TIME , '/Date(' , '' ) , ')/' , '' ) ) AS Start_Time, 
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.END_TIME , '/Date(' , '' ) , ')/' , '' ) ) AS End_Time, 
        source_data.WORK_DESCRIPTION AS Work_Description, 
        source_data.DECOMMISSION AS Decommission, 
        source_data.STATUS AS Status, 
        source_data.CUSTOMER_GROUP AS Customer_Group, 
        source_data.SERIAL_NUMBER AS Serial_Number, 
        source_data.TOOL_ID AS Tool_ID, 
        source_data.PROBABILITY AS Probability, 
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.TABLE_REFRESH_DATE , '/Date(' , '' ) , ')/' , '' ) ) AS Table_Refresh_Date, 
        '{{ invocation_id }}' AS AUDIT_LOG_ID
        FROM source_data
        )
,type_data as 
(
    select
        cast(QUOTE_NUMBER as VARCHAR(16777216)) as QUOTE_NUMBER,
        cast(QUOTE_STATUS as VARCHAR(16777216)) as QUOTE_STATUS,
        cast(QUOTE_DATE as VARCHAR(16777216)) as QUOTE_DATE,
        cast(CONFIG as VARCHAR(16777216)) as CONFIG,
        cast(CONFIG_OLD as VARCHAR(16777216)) as CONFIG_OLD,
        cast(PRODUCT_LINE as VARCHAR(16777216)) as PRODUCT_LINE,
        cast(FAB_LOCATION as VARCHAR(16777216)) as FAB_LOCATION,
        cast(PO_NUMBER as VARCHAR(16777216)) as PO_NUMBER,
        cast(ESTIMATED_TOTAL as NUMBER(38,10)) as ESTIMATED_TOTAL,
        cast(CALC_ESTIMATED_TOTAL as NUMBER(38,10)) as CALC_ESTIMATED_TOTAL,
        cast(REQUESTOR_NAME as VARCHAR(16777216)) as REQUESTOR_NAME,
        cast(CUSTOMER as VARCHAR(16777216)) as CUSTOMER,
        cast(START_TIME as TIMESTAMP_NTZ) as START_TIME,
        cast(END_TIME as TIMESTAMP_NTZ) as END_TIME,
        cast(WORK_DESCRIPTION as VARCHAR(16777216)) as WORK_DESCRIPTION,
        cast(DECOMMISSION as VARCHAR(16777216)) as DECOMMISSION,
        cast(STATUS as VARCHAR(16777216)) as STATUS,
        cast(CUSTOMER_GROUP as VARCHAR(16777216)) as CUSTOMER_GROUP,
        cast(SERIAL_NUMBER as VARCHAR(16777216)) as SERIAL_NUMBER,
        cast(TOOL_ID as VARCHAR(16777216)) as TOOL_ID,
        cast(PROBABILITY as VARCHAR(16777216)) as PROBABILITY,
        cast(TABLE_REFRESH_DATE as TIMESTAMP_NTZ) as TABLE_REFRESH_DATE,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID
    from transform_data
    )
select * from type_data