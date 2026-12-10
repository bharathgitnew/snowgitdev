/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-Lansweeper\TBL_ASSET_CUSTOM__Lansweeper_tblAssetCustom.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\lansweeper\TBL_ASSET_CUSTOM.SQL 
-materialized incremental
-alias TBL_ASSET_CUSTOM 
-incremental_strategy insert_overwrite
-envVariable <<LZ>> 
-sourceSchema LANSWEEPER
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/12/2022 9:15:49 PM
***********************************/
{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    alias='TBL_ASSET_CUSTOM',
    unique_key = []
) }}


with source_data as 
(
    SELECT 
        _FILENAME 
        ,_FILEDATE 
        ,try_variant_get(JSONFIELD, '$["CustID"]', 'DECIMAL(38,9)') AS Cust_ID 
        ,try_variant_get(JSONFIELD, '$["AssetID"]', 'DECIMAL(38,9)') AS Asset_ID 
        ,try_variant_get(JSONFIELD, '$["State"]', 'DECIMAL(38,9)') AS State 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["PurchaseDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Purchase_Date 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Warrantydate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Warranty_date 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["LastPatched"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Last_Patched 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["LastFullBackup"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Last_Full_Backup 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["LastFullimage"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Last_Full_image 
        ,try_variant_get(JSONFIELD, '$["OrderNumber"]', 'STRING') AS Order_Number 
        ,try_variant_get(JSONFIELD, '$["Comments"]', 'STRING') AS Comments 
        ,try_variant_get(JSONFIELD, '$["Location"]', 'STRING') AS Location 
        ,try_variant_get(JSONFIELD, '$["LocationLock"]', 'DECIMAL(38,9)') AS Location_Lock 
        ,try_variant_get(JSONFIELD, '$["Building"]', 'STRING') AS Building 
        ,try_variant_get(JSONFIELD, '$["Department"]', 'STRING') AS Department 
        ,try_variant_get(JSONFIELD, '$["Branchoffice"]', 'STRING') AS Branch_office 
        ,try_variant_get(JSONFIELD, '$["BarCode"]', 'STRING') AS BarCode 
        ,try_variant_get(JSONFIELD, '$["Manufacturer"]', 'STRING') AS Manufacturer 
        ,try_variant_get(JSONFIELD, '$["ManufacturerLock"]', 'DECIMAL(38,9)') AS Manufacturer_Lock 
        ,try_variant_get(JSONFIELD, '$["Contact"]', 'STRING') AS Contact 
        ,try_variant_get(JSONFIELD, '$["ContactLock"]', 'DECIMAL(38,9)') AS Contact_Lock 
        ,try_variant_get(JSONFIELD, '$["Model"]', 'STRING') AS Model 
        ,try_variant_get(JSONFIELD, '$["ModelLock"]', 'DECIMAL(38,9)') AS Model_Lock 
        ,try_variant_get(JSONFIELD, '$["HTTPTitle"]', 'STRING') AS HTTP_Title 
        ,try_variant_get(JSONFIELD, '$["HttpServer"]', 'STRING') AS Http_Server 
        ,try_variant_get(JSONFIELD, '$["HttpsServer"]', 'STRING') AS Https_Server 
        ,try_variant_get(JSONFIELD, '$["SnmpOID"]', 'STRING') AS Snmp_OID 
        ,try_variant_get(JSONFIELD, '$["SMTPheader"]', 'STRING') AS SMTP_header 
        ,try_variant_get(JSONFIELD, '$["FTPheader"]', 'STRING') AS FTPh_eader 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Lastchanged"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Last_changed 
        ,try_variant_get(JSONFIELD, '$["Serialnumber"]', 'STRING') AS Serial_number 
        ,try_variant_get(JSONFIELD, '$["SerialnumberLock"]', 'DECIMAL(38,9)') AS Serial_number_Lock 
        ,try_variant_get(JSONFIELD, '$["Printedpages"]', 'DECIMAL(38,9)') AS Printed_pages 
        ,try_variant_get(JSONFIELD, '$["Printerstatus"]', 'STRING') AS Printer_status 
        ,try_variant_get(JSONFIELD, '$["Custom1"]', 'STRING') AS Custom_1 
        ,try_variant_get(JSONFIELD, '$["Custom2"]', 'STRING') AS Custom_2 
        ,try_variant_get(JSONFIELD, '$["Custom3"]', 'STRING') AS Custom_3 
        ,try_variant_get(JSONFIELD, '$["Custom4"]', 'STRING') AS Custom_4 
        ,try_variant_get(JSONFIELD, '$["Custom5"]', 'STRING') AS Custom_5 
        ,try_variant_get(JSONFIELD, '$["Custom6"]', 'STRING') AS Custom_6 
        ,try_variant_get(JSONFIELD, '$["Custom7"]', 'STRING') AS Custom_7 
        ,try_variant_get(JSONFIELD, '$["Custom8"]', 'STRING') AS Custom_8 
        ,try_variant_get(JSONFIELD, '$["Custom9"]', 'STRING') AS Custom_9 
        ,try_variant_get(JSONFIELD, '$["Custom10"]', 'STRING') AS Custom_10 
        ,try_variant_get(JSONFIELD, '$["Custom11"]', 'STRING') AS Custom_11 
        ,try_variant_get(JSONFIELD, '$["Custom12"]', 'STRING') AS Custom_12 
        ,try_variant_get(JSONFIELD, '$["Custom13"]', 'STRING') AS Custom_13 
        ,try_variant_get(JSONFIELD, '$["Custom14"]', 'STRING') AS Custom_14 
        ,try_variant_get(JSONFIELD, '$["Custom15"]', 'STRING') AS Custom_15 
        ,try_variant_get(JSONFIELD, '$["Custom16"]', 'STRING') AS Custom_16 
        ,try_variant_get(JSONFIELD, '$["Custom17"]', 'STRING') AS Custom_17 
        ,try_variant_get(JSONFIELD, '$["Custom18"]', 'STRING') AS Custom_18 
        ,try_variant_get(JSONFIELD, '$["Custom19"]', 'STRING') AS Custom_19 
        ,try_variant_get(JSONFIELD, '$["Custom20"]', 'STRING') AS Custom_20 
        ,try_variant_get(JSONFIELD, '$["DNSName"]', 'STRING') AS DNS_Name 
        ,try_variant_get(JSONFIELD, '$["SSHServer"]', 'STRING') AS SSH_Server 
        ,try_variant_get(JSONFIELD, '$["PurchaseDateLock"]', 'DECIMAL(38,9)') AS Purchase_Date_Lock 
        ,try_variant_get(JSONFIELD, '$["WarrantyDateLock"]', 'DECIMAL(38,9)') AS Warranty_Date_Lock 
        ,try_variant_get(JSONFIELD, '$["SystemSKU"]', 'STRING') AS System_SKU 
        ,try_variant_get(JSONFIELD, '$["PreventCleanup"]', 'DECIMAL(38,9)') AS Prevent_Cleanup 
        ,try_variant_get(JSONFIELD, '$["LockSystemSKU"]', 'DECIMAL(38,9)') AS Lock_System_SKU 
        ,try_variant_get(JSONFIELD, '$["DmidecodeError"]', 'DECIMAL(38,9)') AS Dmidecode_Error 
        ,try_variant_get(JSONFIELD, '$["PrintedColorPages"]', 'DECIMAL(38,9)') AS Printed_Color_Pages 
        ,try_variant_get(JSONFIELD, '$["PrintedMonoPages"]', 'DECIMAL(38,9)') AS Printed_Mono_Pages 
        ,try_variant_get(JSONFIELD, '$["HardwareVersion"]', 'STRING') AS Hardware_Version 
        ,try_variant_get(JSONFIELD, '$["SoftwareVersion"]', 'STRING') AS Software_Version 
        ,try_variant_get(JSONFIELD, '$["FirmwareVersion"]', 'STRING') AS Firmware_Version 
        ,try_variant_get(JSONFIELD, '$["DeviceVersion"]', 'STRING') AS Device_Version 
        FROM {{ source("LANSWEEPER", "TBLASSETCUSTOM") }} 
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("LANSWEEPER", "TBLASSETCUSTOM") }}) 
        )
,transform_data as
(
    SELECT 
        source_data.ASSET_ID, 
        source_data.BARCODE, 
        source_data.BRANCH_OFFICE, 
        source_data.BUILDING, 
        source_data.COMMENTS, 
        source_data.CONTACT, 
        source_data.CONTACT_LOCK, 
        source_data.CUSTOM_1, 
        source_data.CUSTOM_10, 
        source_data.CUSTOM_11, 
        source_data.CUSTOM_12, 
        source_data.CUSTOM_13, 
        source_data.CUSTOM_14, 
        source_data.CUSTOM_15, 
        source_data.CUSTOM_16, 
        source_data.CUSTOM_17, 
        source_data.CUSTOM_18, 
        source_data.CUSTOM_19, 
        source_data.CUSTOM_2, 
        source_data.CUSTOM_20, 
        source_data.CUSTOM_3, 
        source_data.CUSTOM_4, 
        source_data.CUSTOM_5, 
        source_data.CUSTOM_6, 
        source_data.CUSTOM_7, 
        source_data.CUSTOM_8, 
        source_data.CUSTOM_9, 
        source_data.CUST_ID, 
        source_data.DEPARTMENT, 
        source_data.DEVICE_VERSION, 
        source_data.DMIDECODE_ERROR, 
        source_data.DNS_NAME, 
        source_data.FIRMWARE_VERSION, 
        source_data.FTPH_EADER, 
        source_data.HARDWARE_VERSION, 
        source_data.HTTPS_SERVER, 
        source_data.HTTP_SERVER, 
        source_data.HTTP_TITLE, 
        source_data.LAST_CHANGED, 
        source_data.LAST_FULL_BACKUP, 
        source_data.LAST_FULL_IMAGE, 
        source_data.LAST_PATCHED, 
        source_data.LOCATION, 
        source_data.LOCATION_LOCK, 
        source_data.LOCK_SYSTEM_SKU, 
        source_data.MANUFACTURER, 
        source_data.MANUFACTURER_LOCK, 
        source_data.MODEL, 
        source_data.MODEL_LOCK, 
        source_data.ORDER_NUMBER, 
        source_data.PREVENT_CLEANUP, 
        source_data.PRINTED_COLOR_PAGES, 
        source_data.PRINTED_MONO_PAGES, 
        source_data.PRINTED_PAGES, 
        source_data.PRINTER_STATUS, 
        source_data.PURCHASE_DATE, 
        source_data.PURCHASE_DATE_LOCK, 
        source_data.SERIAL_NUMBER, 
        source_data.SERIAL_NUMBER_LOCK, 
        source_data.SMTP_HEADER, 
        source_data.SNMP_OID, 
        source_data.SOFTWARE_VERSION, 
        source_data.SSH_SERVER, 
        source_data.STATE, 
        source_data.SYSTEM_SKU, 
        source_data.WARRANTY_DATE, 
        source_data.WARRANTY_DATE_LOCK, 
        source_data._FILEDATE 
        ,'{{ invocation_id }}' AS AUDIT_LOG_ID 
        FROM source_data
        )
,type_data as 
(
    select
        cast(CUST_ID as NUMBER(38,0)) as CUST_ID,
        cast(ASSET_ID as NUMBER(38,0)) as ASSET_ID,
        cast(STATE as NUMBER(38,0)) as STATE,
        cast(PURCHASE_DATE as TIMESTAMP_NTZ) as PURCHASE_DATE,
        cast(WARRANTY_DATE as TIMESTAMP_NTZ) as WARRANTY_DATE,
        cast(LAST_PATCHED as TIMESTAMP_NTZ) as LAST_PATCHED,
        cast(LAST_FULL_BACKUP as TIMESTAMP_NTZ) as LAST_FULL_BACKUP,
        cast(LAST_FULL_IMAGE as TIMESTAMP_NTZ) as LAST_FULL_IMAGE,
        cast(ORDER_NUMBER as VARCHAR(16777216)) as ORDER_NUMBER,
        cast(COMMENTS as VARCHAR(16777216)) as COMMENTS,
        cast(LOCATION as VARCHAR(16777216)) as LOCATION,
        cast(LOCATION_LOCK as NUMBER(38,0)) as LOCATION_LOCK,
        cast(BUILDING as VARCHAR(16777216)) as BUILDING,
        cast(DEPARTMENT as VARCHAR(16777216)) as DEPARTMENT,
        cast(BRANCH_OFFICE as VARCHAR(16777216)) as BRANCH_OFFICE,
        cast(BARCODE as VARCHAR(16777216)) as BARCODE,
        cast(MANUFACTURER as VARCHAR(16777216)) as MANUFACTURER,
        cast(MANUFACTURER_LOCK as NUMBER(38,0)) as MANUFACTURER_LOCK,
        cast(CONTACT as VARCHAR(16777216)) as CONTACT,
        cast(CONTACT_LOCK as NUMBER(38,0)) as CONTACT_LOCK,
        cast(MODEL as VARCHAR(16777216)) as MODEL,
        cast(MODEL_LOCK as NUMBER(38,0)) as MODEL_LOCK,
        cast(HTTP_TITLE as VARCHAR(16777216)) as HTTP_TITLE,
        cast(HTTP_SERVER as VARCHAR(16777216)) as HTTP_SERVER,
        cast(HTTPS_SERVER as VARCHAR(16777216)) as HTTPS_SERVER,
        cast(SNMP_OID as VARCHAR(16777216)) as SNMP_OID,
        cast(SMTP_HEADER as VARCHAR(16777216)) as SMTP_HEADER,
        cast(FTPH_EADER as VARCHAR(16777216)) as FTPH_EADER,
        cast(LAST_CHANGED as TIMESTAMP_NTZ) as LAST_CHANGED,
        cast(SERIAL_NUMBER as VARCHAR(16777216)) as SERIAL_NUMBER,
        cast(SERIAL_NUMBER_LOCK as NUMBER(38,0)) as SERIAL_NUMBER_LOCK,
        cast(PRINTED_PAGES as NUMBER(38,0)) as PRINTED_PAGES,
        cast(PRINTER_STATUS as VARCHAR(16777216)) as PRINTER_STATUS,
        cast(CUSTOM_1 as VARCHAR(16777216)) as CUSTOM_1,
        cast(CUSTOM_2 as VARCHAR(16777216)) as CUSTOM_2,
        cast(CUSTOM_3 as VARCHAR(16777216)) as CUSTOM_3,
        cast(CUSTOM_4 as VARCHAR(16777216)) as CUSTOM_4,
        cast(CUSTOM_5 as VARCHAR(16777216)) as CUSTOM_5,
        cast(CUSTOM_6 as VARCHAR(16777216)) as CUSTOM_6,
        cast(CUSTOM_7 as VARCHAR(16777216)) as CUSTOM_7,
        cast(CUSTOM_8 as VARCHAR(16777216)) as CUSTOM_8,
        cast(CUSTOM_9 as VARCHAR(16777216)) as CUSTOM_9,
        cast(CUSTOM_10 as VARCHAR(16777216)) as CUSTOM_10,
        cast(CUSTOM_11 as VARCHAR(16777216)) as CUSTOM_11,
        cast(CUSTOM_12 as VARCHAR(16777216)) as CUSTOM_12,
        cast(CUSTOM_13 as VARCHAR(16777216)) as CUSTOM_13,
        cast(CUSTOM_14 as VARCHAR(16777216)) as CUSTOM_14,
        cast(CUSTOM_15 as VARCHAR(16777216)) as CUSTOM_15,
        cast(CUSTOM_16 as VARCHAR(16777216)) as CUSTOM_16,
        cast(CUSTOM_17 as VARCHAR(16777216)) as CUSTOM_17,
        cast(CUSTOM_18 as VARCHAR(16777216)) as CUSTOM_18,
        cast(CUSTOM_19 as VARCHAR(16777216)) as CUSTOM_19,
        cast(CUSTOM_20 as VARCHAR(16777216)) as CUSTOM_20,
        cast(DNS_NAME as VARCHAR(16777216)) as DNS_NAME,
        cast(SSH_SERVER as VARCHAR(16777216)) as SSH_SERVER,
        cast(PURCHASE_DATE_LOCK as NUMBER(38,0)) as PURCHASE_DATE_LOCK,
        cast(WARRANTY_DATE_LOCK as NUMBER(38,0)) as WARRANTY_DATE_LOCK,
        cast(SYSTEM_SKU as VARCHAR(16777216)) as SYSTEM_SKU,
        cast(PREVENT_CLEANUP as NUMBER(38,0)) as PREVENT_CLEANUP,
        cast(LOCK_SYSTEM_SKU as NUMBER(38,0)) as LOCK_SYSTEM_SKU,
        cast(DMIDECODE_ERROR as NUMBER(38,0)) as DMIDECODE_ERROR,
        cast(PRINTED_COLOR_PAGES as NUMBER(38,0)) as PRINTED_COLOR_PAGES,
        cast(PRINTED_MONO_PAGES as NUMBER(38,0)) as PRINTED_MONO_PAGES,
        cast(HARDWARE_VERSION as VARCHAR(16777216)) as HARDWARE_VERSION,
        cast(SOFTWARE_VERSION as VARCHAR(16777216)) as SOFTWARE_VERSION,
        cast(FIRMWARE_VERSION as VARCHAR(16777216)) as FIRMWARE_VERSION,
        cast(DEVICE_VERSION as VARCHAR(16777216)) as DEVICE_VERSION,
        cast(_FILEDATE as TIMESTAMP_NTZ) as _FILEDATE,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID
    from transform_data
    )
select * from type_data