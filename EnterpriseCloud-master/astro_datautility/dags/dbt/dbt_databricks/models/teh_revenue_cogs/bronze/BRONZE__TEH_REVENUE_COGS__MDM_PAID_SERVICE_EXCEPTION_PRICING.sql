/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\Paid_Service_Pricing__MDM_Paid_Service_Pricing.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\Paid_Service_Exception_Pricing.SQL 
-materialized incremental
-alias Paid_Service_Exception_Pricing 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema MDM
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/17/2022 7:25:00 PM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='MDM_PAID_SERVICE_EXCEPTION_PRICING',
    unique_key = ['Service_Order']
) }}


with source_data as 
(
    SELECT  
        _Filename,
        _Filedate,
        try_variant_get(JSONFIELD, '$["Service Order"]', 'STRING') AS Service_Order, 
        try_variant_get(JSONFIELD, '$["Description"]', 'STRING') AS Description, 
        try_variant_get(JSONFIELD, '$["Hourly Rate"]', 'DECIMAL(38,9)') AS Hourly_Rate, 
        try_variant_get(JSONFIELD, '$["Type"]', 'STRING') AS Type, 
        try_variant_get(JSONFIELD, '$["Program Year"]', 'STRING') AS Program_Year, 
        try_variant_get(JSONFIELD, '$["BU"]', 'STRING') AS BU, 
        try_variant_get(JSONFIELD, '$["PFP PO"]', 'STRING') AS PFP_PO, 
        try_variant_get(JSONFIELD, '$["Mapped SO"]', 'STRING') AS Mapped_SO, 
        try_variant_get(JSONFIELD, '$["Fab"]', 'STRING') AS Fab 
        FROM {{ source("MDM", "PAID_SERVICE_EXCEPTION_PRICING") }} 
        )
,transform_data as
(
    SELECT 
        _Filedate as _FILEDATE,
        _Filename as _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        source_data.SERVICE_ORDER AS Service_Order, 
        source_data.DESCRIPTION AS Description, 
        source_data.HOURLY_RATE AS Hourly_Rate, 
        source_data.TYPE AS Type, 
        source_data.PROGRAM_YEAR AS Program_Year, 
        source_data.BU AS BU, 
        source_data.PFP_PO AS PFP_PO, 
        source_data.MAPPED_SO AS Mapped_SO, 
        source_data.FAB AS Fab        
        FROM source_data
        )
,type_data as 
(
    select    
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        cast(SERVICE_ORDER as VARCHAR(16777216)) as SERVICE_ORDER,
        cast(DESCRIPTION as VARCHAR(16777216)) as DESCRIPTION,
        cast(HOURLY_RATE as NUMBER(38,10)) as HOURLY_RATE,
        cast(TYPE as VARCHAR(16777216)) as TYPE,
        cast(PROGRAM_YEAR as VARCHAR(16777216)) as PROGRAM_YEAR,
        cast(BU as VARCHAR(16777216)) as BU,
        cast(PFP_PO as VARCHAR(16777216)) as PFP_PO,
        cast(MAPPED_SO as VARCHAR(16777216)) as MAPPED_SO,
        cast(FAB as VARCHAR(16777216)) as FAB
    from transform_data
    )
select * from type_data