/**********************************
File built from dbtConvert.ps1
parameters:
-filename C:\Repository\EnterpriseCloud\Snowflake\ODS_2_Common-Ariba\DirectOrder_Header.SQL
-newFile C:\Repository\EnterpriseCloud\dbt\ods_to_common\models\ariba\DirectOrder_Header.SQL
-materialized incremental
-alias DirectOrder_Header
-incremental_strategy merge
-envVariable <<ODS>>
-sourceSchema ARIBA
-sourceDatabase ODS_DEV
-useDistinct no
model file generated on: 2/4/2022 1:10:06 AM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='PROPHET_DemandReturn_History',
    unique_key = []
) }}

with source_data as
(
    SELECT
       DemandReturn.ItemId
      ,DemandReturn.WarehouseRegionId
      ,DemandReturn.WarehouseId
      ,DemandReturn.TransactionType
      ,DemandReturn.OrderMonthDate
      ,DemandReturn.Quantity
      ,_FileName
      ,try_to_timestamp(replace(split_part(_filename,'_',2)||split_part(_filename,'_',3),'.feed.gz',''),'yyyymmddHH24MISS') AS FileDate
    FROM
{{ ref('BRONZE__TEA_PLANNING__PROPHET_DEMANDRETURN') }} DemandReturn
{% if is_tel_incremental() %} WHERE FileDate > IFNULL((SELECT MAX(_FileDate) FROM {{ this }}),'1970-01-01') {% endif %}
)
,transform_data as
(
    SELECT
         ItemId
        ,WarehouseRegionId
        ,WarehouseId
        ,TransactionType
        ,OrderMonthDate
        ,Quantity
        ,REPLACE(LEFT(_FILENAME,CHARINDEX('_',_FILENAME)-1),'DEMANDRETURN/SITETRANRTN','') AS OriginatingSubsidiary
        ,LEFT(WarehouseRegionId,CHARINDEX('-',WarehouseRegionId)-1) AS WarehouseSubsidiary
        ,SUBSTRING(WarehouseRegionId,CHARINDEX('-',WarehouseRegionId)+1) AS WarehouseType
        ,FILEDATE
        ,'{{ invocation_id }}' AS AUDIT_LOG_ID
        ,SHA2('hash_me', 256) as _ROW_HASH -- Adds column to table on full refresh.
    FROM source_data
)
,type_data as
(
    select
         CAST(FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
         CAST(AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
         CAST(_ROW_HASH as varchar(128)) as _ROW_HASH,
         CAST(ItemId AS VARCHAR(16777216)) AS ItemId,
         CAST(WarehouseRegionId AS VARCHAR(16777216)) AS WarehouseRegionId,
         CAST(WarehouseId AS VARCHAR(16777216)) AS WarehouseId,
         CAST(TransactionType AS VARCHAR(16777216)) AS TransactionType,
         CAST(OrderMonthDate AS NUMBER(38,0)) AS OrderMonthDate,
         CAST(Quantity AS NUMBER(38,10)) AS Quantity,
         CAST(OriginatingSubsidiary AS VARCHAR(16777216)) AS OriginatingSubsidiary,
         CAST(WarehouseSubsidiary AS VARCHAR(16777216)) AS WarehouseSubsidiary,
         CAST(WarehouseType AS VARCHAR(16777216)) AS WarehouseType
    from transform_data
    )
select * from type_data