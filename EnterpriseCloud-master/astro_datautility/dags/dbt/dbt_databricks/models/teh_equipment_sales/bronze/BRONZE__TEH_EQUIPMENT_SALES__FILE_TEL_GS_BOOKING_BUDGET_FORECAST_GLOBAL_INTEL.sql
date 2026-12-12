{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='FILE_TEL_GS_BOOKING_BUDGET_FORECAST_GLOBAL_INTEL',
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
 _Filename as _FILENAME
,_Filedate as _FILEDATE
,try_variant_get(JSONFIELD, '$["Account Code"]', 'STRING') AS AccountCode
,try_variant_get(JSONFIELD, '$["Account Name"]', 'STRING') AS AccountName
,try_variant_get(JSONFIELD, '$["Area"]', 'STRING') AS Area
,try_variant_get(JSONFIELD, '$["AreaName"]', 'STRING') AS AreaName
,try_variant_get(JSONFIELD, '$["BU"]', 'STRING') AS BusinessUnitCode
,try_variant_get(JSONFIELD, '$["BU Name"]', 'STRING') AS BusinessUnitName
,try_variant_get(JSONFIELD, '$["Booking Amount(\)"]', 'STRING') AS BookingAmount
,try_variant_get(JSONFIELD, '$["Booking Amount(\100M)"]', 'STRING') AS BookingAmount100M
,try_variant_get(JSONFIELD, '$["Booking Month"]', 'STRING') AS BookingMonth
,try_variant_get(JSONFIELD, '$["CST Flag"]', 'STRING') AS CSTFlag
,try_variant_get(JSONFIELD, '$["Customer Code"]', 'STRING') AS CustomerCode
,try_variant_get(JSONFIELD, '$["Customer Name"]', 'STRING') AS CustomerName
,try_variant_get(JSONFIELD, '$["End User Code"]', 'STRING') AS EndUserCode
,try_variant_get(JSONFIELD, '$["End User Name"]', 'STRING') AS EndUserName
,try_variant_get(JSONFIELD, '$["FY"]', 'STRING') AS FiscalYear
,try_variant_get(JSONFIELD, '$["Opportunity"]', 'STRING') AS Opportunity
,try_variant_get(JSONFIELD, '$["Product Name"]', 'STRING') AS ProductName
,try_variant_get(JSONFIELD, '$["QT"]', 'STRING') AS Quarter
,try_variant_get(JSONFIELD, '$["SO"]', 'STRING') AS SalesOrderNumber
,try_variant_get(JSONFIELD, '$["SUB BU"]', 'STRING') AS SubBusinessUnitName
,try_variant_get(JSONFIELD, '$["Sales Category Code"]', 'STRING') AS SalesCategoryCode
,try_variant_get(JSONFIELD, '$["Sales Category Name"]', 'STRING') AS SalesCategoryName

,try_variant_get(JSONFIELD, '$["KA"]', 'STRING') AS KA
,try_variant_get(JSONFIELD, '$["LEVEL"]', 'STRING') AS LEVEL
,try_variant_get(JSONFIELD, '$["Level2"]', 'STRING') AS Level2
,try_variant_get(JSONFIELD, '$["Q'ty"]', 'STRING') AS Quantity
,try_variant_get(JSONFIELD, '$["EU Request Date"]', 'STRING') AS EuropeRequestDate
,try_variant_get(JSONFIELD, '$["Delivery Date"]', 'STRING') AS DeliveryDate
,try_variant_get(JSONFIELD, '$["Custom Clearence Date"]', 'STRING') AS CustomClearenceDate
,try_variant_get(JSONFIELD, '$["On Dock Date"]', 'STRING') AS OnDockDate
,try_variant_get(JSONFIELD, '$["Sales Date"]', 'STRING') AS SalesDate
,try_variant_get(JSONFIELD, '$["Machine Serial NO"]', 'STRING') AS MachineSerialNumber
,try_variant_get(JSONFIELD, '$["Dist Flag"]', 'STRING') AS DistributionFlag
,try_variant_get(JSONFIELD, '$["Loan Flag"]', 'STRING') AS LoanFlag
,try_variant_get(JSONFIELD, '$["Investment Code"]', 'STRING') AS InvestmentCode
,try_variant_get(JSONFIELD, '$["POR"]', 'STRING') AS ProcessOfRecord
,try_variant_get(JSONFIELD, '$["Back Up"]', 'STRING') AS BackUp
,try_variant_get(JSONFIELD, '$["Degree of sales Uncertainty"]', 'STRING') AS DegreeOfSalesUncertainty
,try_variant_get(JSONFIELD, '$["Investment Sub Code"]', 'STRING') AS InvestmentSubCode
,try_variant_get(JSONFIELD, '$["Device Code(Lv1)"]', 'STRING') AS Device1Code
,try_variant_get(JSONFIELD, '$["Device Name(Lv1)"]', 'STRING') AS Device1Name
,try_variant_get(JSONFIELD, '$["Device Code(Lv2)"]', 'STRING') AS Device2Code
,try_variant_get(JSONFIELD, '$["Device Name(Lv2)"]', 'STRING') AS Device2Name
,(SELECT NEXT_FILE_INGESTION_LOG_ID FROM incremental_FileIngestionLogId) AS FileIngestionLogId
FROM {{ source("SHAREPOINT", "GS_INTEL_BOOKING_BUDGET_DETAILS") }} SourceData
where _filedate like 
    (SELECT TRY_TO_TIMESTAMP(MAX(RUN_TIME),'YYYY-MM-DD_HH24_MI_SS_FF6')
			FROM {{ source("SHAREPOINT", "CONTROLTABLE") }}
			WHERE TABLE_NAME = 'GS_INTEL_BOOKING_BUDGET_DETAILS')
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