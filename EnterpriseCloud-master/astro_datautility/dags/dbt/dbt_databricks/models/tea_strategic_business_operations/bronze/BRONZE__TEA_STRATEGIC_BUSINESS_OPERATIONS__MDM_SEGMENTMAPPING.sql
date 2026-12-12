/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\SegmentMapping__MDM_SegmentMapping.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\SegmentMapping.SQL 
-materialized incremental
-alias SegmentMapping 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema MDM
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/17/2022 7:25:01 PM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='MDM_SEGMENTMAPPING',
    unique_key = ['SegmentCode']
) }}


with source_data as 
(
    SELECT 
            _FILEDATE,
            _FILENAME,
            try_variant_get(JSONFIELD, '$["Segment Code"]', 'STRING') AS SegmentCode, 
        	try_variant_get(JSONFIELD, '$["Segment Description"]', 'STRING') AS SegmentDescription, 
        	try_variant_get(JSONFIELD, '$["Segment Short Name"]', 'STRING') AS SegmentShortName, 
        	try_variant_get(JSONFIELD, '$["Segment Group"]', 'STRING') AS SegmentGroup, 
        	try_variant_get(JSONFIELD, '$["Standard Machine BU"]', 'STRING') AS StandardMachineBU, 
        	try_variant_get(JSONFIELD, '$["Group Machine BU"]', 'STRING') AS GroupMachineBU, 
        	try_variant_get(JSONFIELD, '$["Paid Service Forecast Machine BU"]', 'STRING') AS PaidServiceForecastMachineBU, 
        	try_variant_get(JSONFIELD, '$["Sales_Forecast_BU_Name"]', 'STRING') AS SalesForecastBUName, 
        	try_variant_get(JSONFIELD, '$["Sales_Forecast_BU_Group"]', 'STRING') AS SalesForecastBUGroup, 
        	try_variant_get(JSONFIELD, '$["FS Flag"]', 'STRING') AS FSFlag, 
        	try_variant_get(JSONFIELD, '$["FS_BU_Group"]', 'STRING') AS FSBUGroup 
        FROM {{ source("MDM", "SEGMENTMAPPING") }} 
        )
,transform_data as
(
    SELECT 
        _FILEDATE,
        _FILENAME,
        source_data.SEGMENTCODE AS SegmentCode, 
        source_data.SEGMENTDESCRIPTION AS SegmentDescription, 
        source_data.SEGMENTSHORTNAME AS SegmentShortName, 
        source_data.SEGMENTGROUP AS SegmentGroup, 
        source_data.STANDARDMACHINEBU AS StandardMachineBU, 
        source_data.GROUPMACHINEBU AS GroupMachineBU, 
        source_data.PAIDSERVICEFORECASTMACHINEBU AS PaidServiceForecastMachineBU, 
        source_data.SALESFORECASTBUNAME AS SalesForecastBUName, 
        source_data.SALESFORECASTBUGROUP AS SalesForecastBUGroup, 
        source_data.FSFLAG AS FSFlag, 
        source_data.FSBUGROUP AS FSBUGroup, 
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH -- Adds column to table on full refresh.  
        FROM source_data
        )
,type_data as 
(
    select
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID as _AUDIT_LOG_ID,
        _ROW_HASH as _ROW_HASH,
        SEGMENTCODE as SEGMENTCODE,
        SEGMENTDESCRIPTION as SEGMENTDESCRIPTION,
        SEGMENTSHORTNAME as SEGMENTSHORTNAME,
        SEGMENTGROUP as SEGMENTGROUP,
        STANDARDMACHINEBU as STANDARDMACHINEBU,
        GROUPMACHINEBU as GROUPMACHINEBU,
        PAIDSERVICEFORECASTMACHINEBU as PAIDSERVICEFORECASTMACHINEBU,
        SALESFORECASTBUNAME as SALESFORECASTBUNAME,
        SALESFORECASTBUGROUP as SALESFORECASTBUGROUP,
        FSFLAG as FSFLAG,
        FSBUGROUP as FSBUGROUP
    from transform_data
    )
select * from type_data