/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\Customer_Group_Mapping__MDM_Customer_Group.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\Customer_Group_Mapping.SQL 
-materialized incremental
-alias Customer_Group_Mapping 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema MDM
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/17/2022 7:24:59 PM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='MDM_CUSTOMER_GROUP_MAPPING',
    unique_key = ['CustomerCode']
) }}


with source_data as 
(
    SELECT 
        _Filename,
        _Filedate,
        try_variant_get(JSONFIELD, '$["Customer Code"]', 'STRING') AS CustomerCode, 
        try_variant_get(JSONFIELD, '$["FST Customer Group"]', 'STRING') AS FSTCustomerGroup, 
        try_variant_get(JSONFIELD, '$["Baan Customer Name"]', 'STRING') AS BaanCustomerName, 
        try_variant_get(JSONFIELD, '$["Sales Customer Group"]', 'STRING') AS SalesCustomerGroup, 
        try_variant_get(JSONFIELD, '$["Customer Short Name"]', 'STRING') AS CustomerShortName 
        FROM {{ source("MDM", "CUSTOMER_GROUP_MAPPING") }} 
        WHERE _FileDate = (SELECT MAX(_FileDate) FROM {{ source("MDM", "CUSTOMER_GROUP_MAPPING") }}) 
        )
,transform_data as
(
    SELECT 
        _Filedate as _FILEDATE,
        _Filename as _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        source_data.CUSTOMERCODE AS CustomerCode, 
        source_data.FSTCUSTOMERGROUP AS FSTCustomerGroup, 
        source_data.BAANCUSTOMERNAME AS BaanCustomerName, 
        source_data.SALESCUSTOMERGROUP AS SalesCustomerGroup, 
        source_data.CUSTOMERSHORTNAME AS CustomerShortName          
        FROM source_data
        )
,type_data as 
(
    select
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        cast(CUSTOMERCODE as VARCHAR(16777216)) as CUSTOMERCODE,
        cast(FSTCUSTOMERGROUP as VARCHAR(16777216)) as FSTCUSTOMERGROUP,
        cast(BAANCUSTOMERNAME as VARCHAR(16777216)) as BAANCUSTOMERNAME,
        cast(SALESCUSTOMERGROUP as VARCHAR(16777216)) as SALESCUSTOMERGROUP,
        cast(CUSTOMERSHORTNAME as VARCHAR(16777216)) as CUSTOMERSHORTNAME        
    from transform_data
    )
select * from type_data