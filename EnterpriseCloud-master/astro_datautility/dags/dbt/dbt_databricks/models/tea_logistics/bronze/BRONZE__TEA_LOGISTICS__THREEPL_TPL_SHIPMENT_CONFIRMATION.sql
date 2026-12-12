/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Sources\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-Carma\REQUESTSERVICE__CARMA_REQUESTSERVICE.SQL 
-newFile C:\Sources\Repos\EnterpriseCloud\dbt\lz_to_ods\models\carma\REQUEST_SERVICE.SQL 
-materialized incremental
-alias REQUEST_SERVICE 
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
    alias='THREEPL_TPL_SHIPMENT_CONFIRMATION',
    unique_key = ['SHIPMENT_CONFIRMATION_ID',
    'DOCUMENT_NUMBER',
    'LINE_NUMBER']
) }}


with source_data as 
(
    SELECT 
         _FILENAME,
         _FILEDATE,
         try_variant_get(JSONFIELD, '$["Shipment_Confirmation_Id"]', 'DECIMAL(38,9)') AS Shipment_Confirmation_Id, 
         try_variant_get(JSONFIELD, '$["Document_Number"]', 'DECIMAL(38,9)') AS Document_Number, 
         try_variant_get(JSONFIELD, '$["Line_Number"]', 'DECIMAL(38,9)') AS Line_Number, 
         try_variant_get(JSONFIELD, '$["Material_Number"]', 'STRING')  AS Material_Number, 
         try_variant_get(JSONFIELD, '$["WMS_Batch_Number"]', 'STRING')  AS WMS_Batch_Number, 
         try_variant_get(JSONFIELD, '$["Picking_Quantity"]', 'DECIMAL(38,9)') AS Picking_Quantity, 
         try_variant_get(JSONFIELD, '$["Serial_Number"]', 'STRING') AS Serial_Number, 
         try_variant_get(JSONFIELD, '$["House_Airway_Bill_Number"]', 'STRING')  AS House_Airway_Bill_Number, 
         try_variant_get(JSONFIELD, '$["Tracking_Number"]', 'STRING') AS Tracking_Number, 
         try_variant_get(JSONFIELD, '$["Shipment_Carrier"]', 'STRING') AS Shipment_Carrier, 
         try_variant_get(JSONFIELD, '$["TPL_Order_Number"]', 'STRING') AS TPL_Order_Number, 
         try_variant_get(JSONFIELD, '$["TPL_Account_Number"]', 'STRING') AS TPL_Account_Number, 
         try_variant_get(JSONFIELD, '$["TPL_Warehouse"]', 'STRING')  AS TPL_Warehouse, 
         try_variant_get(JSONFIELD, '$["Storage_Location"]', 'STRING')  AS Storage_Location,
         try_variant_get(JSONFIELD, '$["Goods_Issue_Date"]', 'DECIMAL(38,9)') AS Goods_Issue_Date,
         try_variant_get(JSONFIELD, '$["Goods_Issue_Time"]', 'DECIMAL(38,9)') AS Goods_Issue_Time,
         try_variant_get(JSONFIELD, '$["Repair_Material_Number"]', 'STRING') AS Repair_Material_Number,
         try_variant_get(JSONFIELD, '$["Service_Level"]', 'STRING') AS Service_Level,
         try_variant_get(JSONFIELD, '$["Processed"]', 'INT') AS Processed,
         TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Process_Dt"]', 'STRING') ,'/Date()/')) AS Process_Dt,
         try_variant_get(JSONFIELD, '$["Process_Id"]', 'INT') AS Process_Id,
         try_variant_get(JSONFIELD, '$["Error"]', 'BOOLEAN') AS Error,
         try_variant_get(JSONFIELD, '$["Error_Message"]', 'STRING') AS Error_Message
    FROM {{ source("THREEPL", "TPL_SHIPMENT_CONFIRMATION") }} as s
    {% if is_tel_incremental() %} WHERE _FILEDATE > IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01') {% endif %}
	QUALIFY (ROW_NUMBER() OVER (PARTITION BY Shipment_Confirmation_Id,Document_Number,Line_Number ORDER BY _FILEDATE DESC )) = 1
)
,transform_data as
(
    SELECT 
       _FILENAME
      ,_FILEDATE
      ,'{{ invocation_id }}' AS _AUDIT_LOG_ID
      ,SHA2('hash_me', 256) as _ROW_HASH -- Adds column to table on full refresh.
	  ,try_to_number(Shipment_Confirmation_Id,38,0) AS Shipment_Confirmation_Id
      ,try_to_number(Document_Number,38,0) AS Document_Number
      ,try_to_number(Line_Number,38,0) AS Line_Number
      ,Material_Number
      ,WMS_Batch_Number
      ,try_to_number(Picking_Quantity,38,0) AS Picking_Quantity
      ,Serial_Number
      ,House_Airway_Bill_Number
      ,Tracking_Number
      ,Shipment_Carrier
      ,TPL_Order_Number
      ,TPL_Account_Number
      ,TPL_Warehouse
      ,Storage_Location
      ,try_to_number(Goods_Issue_Date,38,0) AS Goods_Issue_Date
      ,try_to_number(Goods_Issue_Time,38,0) AS Goods_Issue_Time
      ,Repair_Material_Number
      ,Service_Level
      ,try_to_number(Processed,38,0) AS Processed
      ,Process_Dt
      ,try_to_number(Process_ID,38,0) AS Process_ID
      ,Error
      ,Error_Message
    FROM source_data
)
,type_data as 
(
    select
       CAST(_FILENAME AS varchar(128)) AS _FILENAME
      ,CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
      ,CAST(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID
      ,CAST(_ROW_HASH as varchar(128)) as _ROW_HASH
	  ,CAST(Shipment_Confirmation_Id AS NUMBER(38,0)) AS  Shipment_Confirmation_Id
      ,CAST(Document_Number AS NUMBER(38,0)) AS  Document_Number
      ,CAST(Line_Number AS NUMBER(38,0)) AS  Line_Number
      ,CAST(Material_Number AS VARCHAR(16777216)) AS Material_Number
      ,CAST(WMS_Batch_Number AS VARCHAR(16777216)) AS WMS_Batch_Number
      ,CAST(Picking_Quantity AS NUMBER(38,0)) AS  Picking_Quantity
      ,CAST(Serial_Number AS VARCHAR(16777216)) AS Serial_Number
      ,CAST(House_Airway_Bill_Number AS VARCHAR(16777216)) AS House_Airway_Bill_Number
      ,CAST(Tracking_Number AS VARCHAR(16777216)) AS Tracking_Number
      ,CAST(Shipment_Carrier AS VARCHAR(16777216)) AS Shipment_Carrier
      ,CAST(TPL_Order_Number AS VARCHAR(16777216)) AS TPL_Order_Number
      ,CAST(TPL_Account_Number AS VARCHAR(16777216)) AS TPL_Account_Number
      ,CAST(TPL_Warehouse AS VARCHAR(16777216)) AS TPL_Warehouse
      ,CAST(Storage_Location AS VARCHAR(16777216)) AS Storage_Location
      ,CAST(Goods_Issue_Date AS NUMBER(38,0)) AS  Goods_Issue_Date
      ,CAST(Goods_Issue_Time AS NUMBER(38,0)) AS  Goods_Issue_Time
      ,CAST(Repair_Material_Number AS VARCHAR(16777216)) AS Repair_Material_Number
      ,CAST(Service_Level AS VARCHAR(16777216)) AS Service_Level
      ,CAST(Processed AS NUMBER(38,0)) AS  Processed
      ,CAST(Process_Dt AS TIMESTAMP_NTZ) AS Process_Dt
      ,CAST(Process_ID AS NUMBER(38,0)) AS  Process_ID
      ,CAST(Error AS VARCHAR(16777216)) AS Error
      ,CAST(Error_Message AS VARCHAR(16777216)) AS Error_Message
      
    from transform_data
)
select * from type_data