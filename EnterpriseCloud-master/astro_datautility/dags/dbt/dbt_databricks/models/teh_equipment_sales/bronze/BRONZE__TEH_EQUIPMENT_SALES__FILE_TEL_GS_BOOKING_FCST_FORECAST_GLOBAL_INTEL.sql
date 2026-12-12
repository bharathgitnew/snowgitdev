{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='FILE_TEL_GS_BOOKING_FCST_FORECAST_GLOBAL_INTEL',
    unique_key = []
) }}


with incremental_FileIngestionLogId as
(
    SELECT
        COALESCE(MAX(FileIngestionLogId),0)+1 AS NEXT_FILE_INGESTION_LOG_ID
    FROM {{ this }}
    WHERE _FILEDATE NOT IN (SELECT _FILEDATE FROM {{this}})
), source_data as  
(

 SELECT
    SourceData._Filename AS _FILENAME,
    SourceData._Filedate AS _FILEDATE,
    SourceData.try_variant_get(JSONFIELD, '$["Account Code"]', 'STRING') AS AccountCode,
    SourceData.try_variant_get(JSONFIELD, '$["Account Name"]', 'STRING') AS AccountName,
    SourceData.try_variant_get(JSONFIELD, '$["Area"]', 'STRING') AS Area,
    SourceData.try_variant_get(JSONFIELD, '$["AreaName"]', 'STRING') AS AreaName,
    SourceData.try_variant_get(JSONFIELD, '$["BU"]', 'STRING') AS BusinessUnitCode,
    SourceData.try_variant_get(JSONFIELD, '$["BU Name"]', 'STRING') AS BusinessUnitName,
    SourceData.try_variant_get(JSONFIELD, '$["Booking Amount(\)"]', 'STRING') AS BookingAmount,
    SourceData.try_variant_get(JSONFIELD, '$["Booking Amount(\100M)"]', 'STRING') AS BookingAmount100M,
    SourceData.try_variant_get(JSONFIELD, '$["Booking Month"]', 'STRING') AS BookingMonth,
    SourceData.try_variant_get(JSONFIELD, '$["CST Flag"]', 'STRING') AS CSTFlag,
    SourceData.try_variant_get(JSONFIELD, '$["Customer Code"]', 'STRING') AS CustomerCode,
    SourceData.try_variant_get(JSONFIELD, '$["Customer Name"]', 'STRING') AS CustomerName,
    SourceData.try_variant_get(JSONFIELD, '$["End User Code"]', 'STRING') AS EndUserCode,
    SourceData.try_variant_get(JSONFIELD, '$["End User Name"]', 'STRING') AS EndUserName,
    SourceData.try_variant_get(JSONFIELD, '$["FY"]', 'STRING') AS FiscalYear,
    SourceData.try_variant_get(JSONFIELD, '$["Opportunity"]', 'STRING') AS Opportunity,
    SourceData.try_variant_get(JSONFIELD, '$["Product Name"]', 'STRING') AS ProductName,
    
    SourceData.try_variant_get(JSONFIELD, '$["QT"]', 'STRING') AS Quarter,
    SourceData.try_variant_get(JSONFIELD, '$["SO"]', 'STRING') AS SalesOrderNumber,
    SourceData.try_variant_get(JSONFIELD, '$["SUB BU"]', 'STRING') AS SubBusinessUnitName,
    SourceData.try_variant_get(JSONFIELD, '$["Sales Category Code"]', 'STRING') AS SalesCategoryCode,
    SourceData.try_variant_get(JSONFIELD, '$["Sales Category Name"]', 'STRING') AS SalesCategoryName,
    SourceData.try_variant_get(JSONFIELD, '$["KA"]', 'STRING') AS KA,
    SourceData.try_variant_get(JSONFIELD, '$["LEVEL"]', 'STRING') AS LEVEL,
    SourceData.try_variant_get(JSONFIELD, '$["Level2"]', 'STRING') AS Level2,
    SourceData.try_variant_get(JSONFIELD, '$["Q'ty"]', 'STRING') AS Quantity,
    SourceData.try_variant_get(JSONFIELD, '$["EU Request Date"]', 'STRING') AS EuropeRequestDate,
    SourceData.try_variant_get(JSONFIELD, '$["Delivery Date"]', 'STRING') AS DeliveryDate,
    SourceData.try_variant_get(JSONFIELD, '$["Custom Clearence Date"]', 'STRING') AS CustomClearenceDate,
    SourceData.try_variant_get(JSONFIELD, '$["On Dock Date"]', 'STRING') AS OnDockDate,
    SourceData.try_variant_get(JSONFIELD, '$["Sales Date"]', 'STRING') AS SalesDate,
    SourceData.try_variant_get(JSONFIELD, '$["Machine Serial NO"]', 'STRING') AS MachineSerialNumber,
    SourceData.try_variant_get(JSONFIELD, '$["Dist Flag"]', 'STRING') AS DistributionFlag,
    SourceData.try_variant_get(JSONFIELD, '$["Loan Flag"]', 'STRING') AS LoanFlag,
    SourceData.try_variant_get(JSONFIELD, '$["Investment Code"]', 'STRING') AS InvestmentCode,
    SourceData.try_variant_get(JSONFIELD, '$["POR"]', 'STRING') AS ProcessOfRecord,
    SourceData.try_variant_get(JSONFIELD, '$["Back Up"]', 'STRING') AS BackUp,
    SourceData.try_variant_get(JSONFIELD, '$["Degree of sales Uncertainty"]', 'STRING') AS DegreeOfSalesUncertainty,
    SourceData.try_variant_get(JSONFIELD, '$["Investment Sub Code"]', 'STRING') AS InvestmentSubCode,
    SourceData.try_variant_get(JSONFIELD, '$["Device Code(Lv1)"]', 'STRING') AS Device1Code,
    SourceData.try_variant_get(JSONFIELD, '$["Device Name(Lv1)"]', 'STRING') AS Device1Name,
    SourceData.try_variant_get(JSONFIELD, '$["Device Code(Lv2)"]', 'STRING') AS Device2Code,
    SourceData.try_variant_get(JSONFIELD, '$["Device Name(Lv2)"]', 'STRING') AS Device2Name,
(SELECT NEXT_FILE_INGESTION_LOG_ID FROM incremental_FileIngestionLogId) AS FileIngestionLogId
FROM {{ source("SHAREPOINT", "GS_INTEL_BOOKING_FCST_DETAILS") }} SourceData
where _filedate like 
    (SELECT TRY_TO_TIMESTAMP(MAX(RUN_TIME),'YYYY-MM-DD_HH24_MI_SS_FF6')
			FROM {{ source("SHAREPOINT", "CONTROLTABLE") }}
			WHERE TABLE_NAME = 'GS_INTEL_BOOKING_FCST_DETAILS')
),
transform_data as (
    SELECT
    '{{ invocation_id }}' AS _AUDIT_LOG_ID,
    SHA2('hash_me', 256) AS _ROW_HASH,
    _FILENAME,
    _FILEDATE,
    AccountCode,
    AccountName,
    Area,
    AreaName,
    BusinessUnitCode,
    BusinessUnitName,
    CAST(REPLACE(BookingAmount, ',', '') AS DECIMAL(18, 2)) as BookingAmount,
    CAST(REPLACE(BookingAmount100M, ',', '') AS DECIMAL(18, 2)) as BookingAmount100M,
    BookingMonth,
    CSTFlag,
    CustomerCode,
    CustomerName,
    EndUserCode,
    EndUserName,
    FiscalYear,
    Opportunity,
    ProductName,
    
    Quarter,
    SalesOrderNumber,
    SubBusinessUnitName,
    SalesCategoryCode,
    SalesCategoryName,
    KA,
    LEVEL,
    LEVEL2,
    Quantity,
    EuropeRequestDate::DATE AS EuropeRequestDate,
    DeliveryDate::DATE AS DeliveryDate,
    CustomClearenceDate::DATE AS CustomClearenceDate,
    OnDockDate::DATE AS OnDockDate,
    SalesDate::DATE AS SalesDate,
    MachineSerialNumber,
    DistributionFlag,
    LoanFlag,
    InvestmentCode,
    ProcessOfRecord,
    BackUp,
    DegreeOfSalesUncertainty,
    InvestmentSubCode,
    Device1Code,
    Device1Name,
    Device2Code,
    Device2Name,
    FileIngestionLogId

from source_data),

type_data as (
    select 
        
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        
        _FILENAME,
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        AccountCode,
    AccountName,
    Area,
    AreaName,
    BusinessUnitCode,
    BusinessUnitName,
    BookingAmount,
    BookingAmount100M,
    BookingMonth,
    CSTFlag,
    CustomerCode,
    CustomerName,
    EndUserCode,
    EndUserName,
    FiscalYear,
    Opportunity,
    ProductName,
    
    Quarter,
    SalesOrderNumber,
    SubBusinessUnitName,
    SalesCategoryCode,
    SalesCategoryName,
    KA,
    LEVEL,
    LEVEL2,
    Quantity,
    EuropeRequestDate,
    DeliveryDate,
    CustomClearenceDate,
    OnDockDate,
    SalesDate,
    MachineSerialNumber,
    DistributionFlag,
    LoanFlag,
    InvestmentCode,
    ProcessOfRecord,
    BackUp,
    DegreeOfSalesUncertainty,
    InvestmentSubCode,
    Device1Code,
    Device1Name,
    Device2Code,
    Device2Name,
    (SELECT NEXT_FILE_INGESTION_LOG_ID FROM incremental_FileIngestionLogId) AS FileIngestionLogId
        from transform_data
)

select * from type_data