/**********************************
File built from dbtConvert.ps1
parameters:
-filename C:\Sources\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-File\GSUSSalesHistory__File_GSUSSalesHistory.SQL
-newFile C:\Sources\Repos\EnterpriseCloud\dbt\lz_to_ods\models\file\GSUSSalesHistory.SQL
-materialized incremental
-alias GSUSSalesHistory
-incremental_strategy insert_overwrite
-envVariable <<LZ>>
-sourceSchema FILE
-sourceDatabase LZ_DEV
-useDistinct $false
model file generated on: 1/10/2022 11:56:58 AM
***********************************/
{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    alias='GSUSSalesHistory',
    unique_key = []
) }}


with source_data as
(
    SELECT
        _FILENAME,
        _FILEDATE,
        sales.try_variant_get(JSONFIELD, '$["FiscalYear"]', 'STRING') AS FiscalYear,
        sales.try_variant_get(JSONFIELD, '$["Quarter"]', 'STRING') AS Quarter,
        TO_TIMESTAMP_NTZ(TRIM(sales.try_variant_get(JSONFIELD, '$["SalesMonth"]', 'STRING'),'/Date()/')) as SalesMonth,
        sales.try_variant_get(JSONFIELD, '$["BusinessUnitCode"]', 'STRING') AS BusinessUnitCode,
        sales.try_variant_get(JSONFIELD, '$["KA"]', 'STRING') AS KA,
        sales.try_variant_get(JSONFIELD, '$["BusinessUnitName"]', 'STRING') AS BusinessUnitName,
        sales.try_variant_get(JSONFIELD, '$["SubBusinessUnitName"]', 'STRING') AS SubBusinessUnitName,
        sales.try_variant_get(JSONFIELD, '$["SalesOrderNumber"]', 'STRING') AS SalesOrderNumber,
        sales.try_variant_get(JSONFIELD, '$["AccountCode"]', 'STRING') AS AccountCode,
        sales.try_variant_get(JSONFIELD, '$["AccountName"]', 'STRING') AS AccountName,
        sales.try_variant_get(JSONFIELD, '$["CustomerCode"]', 'STRING') AS CustomerCode,
        sales.try_variant_get(JSONFIELD, '$["CustomerName"]', 'STRING') AS CustomerName,
        sales.try_variant_get(JSONFIELD, '$["EndUserCode"]', 'STRING') AS EndUserCode,
        sales.try_variant_get(JSONFIELD, '$["EndUserName"]', 'STRING') AS EndUserName,
        sales.try_variant_get(JSONFIELD, '$["Opportunity"]', 'STRING') AS Opportunity,
        sales.try_variant_get(JSONFIELD, '$["ProductName"]', 'STRING') AS ProductName,
        sales.try_variant_get(JSONFIELD, '$["Level"]', 'INT') AS Level,
        sales.try_variant_get(JSONFIELD, '$["Level2"]', 'INT') AS Level2,
        sales.try_variant_get(JSONFIELD, '$["SalesAmount"]', 'DECIMAL(38,9)') AS SalesAmount,
        sales.try_variant_get(JSONFIELD, '$["DirectMargin"]', 'DECIMAL(38,9)') AS DirectMargin,
        sales.try_variant_get(JSONFIELD, '$["SalesAmount100M"]', 'DECIMAL(38,9)') AS SalesAmount100M,
        sales.try_variant_get(JSONFIELD, '$["DirectMargin100M"]', 'DECIMAL(38,9)') AS DirectMargin100M,
        sales.try_variant_get(JSONFIELD, '$["Quantity"]', 'INT') AS Quantity,
        TO_TIMESTAMP_NTZ(TRIM(sales.try_variant_get(JSONFIELD, '$["EuropeRequestDate"]', 'STRING'),'/Date()/')) as EuropeRequestDate,
        TO_TIMESTAMP_NTZ(TRIM(sales.try_variant_get(JSONFIELD, '$["DeliveryDate"]', 'STRING'),'/Date()/')) as DeliveryDate,
        TO_TIMESTAMP_NTZ(TRIM(sales.try_variant_get(JSONFIELD, '$["CustomClearenceDate"]', 'STRING'),'/Date()/')) as CustomClearenceDate,
        TO_TIMESTAMP_NTZ(TRIM(sales.try_variant_get(JSONFIELD, '$["OnDockDate"]', 'STRING'),'/Date()/')) as OnDockDate,
        TO_TIMESTAMP_NTZ(TRIM(sales.try_variant_get(JSONFIELD, '$["SalesDate"]', 'STRING'),'/Date()/')) as SalesDate,
        sales.try_variant_get(JSONFIELD, '$["MachineSerialNumber"]', 'STRING') AS MachineSerialNumber,
        sales.try_variant_get(JSONFIELD, '$["SalesCategoryCode"]', 'STRING') AS SalesCategoryCode,
        sales.try_variant_get(JSONFIELD, '$["SalesCategoryName"]', 'STRING') AS SalesCategoryName,
        sales.try_variant_get(JSONFIELD, '$["Area"]', 'STRING') AS Area,
        sales.try_variant_get(JSONFIELD, '$["AreaName"]', 'STRING') AS AreaName,
        sales.try_variant_get(JSONFIELD, '$["DistributionFlag"]', 'STRING') AS DistributionFlag,
        sales.try_variant_get(JSONFIELD, '$["LoanFlag"]', 'STRING') AS LoanFlag,
        sales.try_variant_get(JSONFIELD, '$["CSTFlag"]', 'STRING') AS CSTFlag,
        sales.try_variant_get(JSONFIELD, '$["InvestmentCode"]', 'STRING') AS InvestmentCode,
        sales.try_variant_get(JSONFIELD, '$["ProcessOfRecord"]', 'TINYINT') AS ProcessOfRecord,
        sales.try_variant_get(JSONFIELD, '$["BackUp"]', 'TINYINT') AS BackUp,
        sales.try_variant_get(JSONFIELD, '$["DegreeOfSalesUncertainty"]', 'TINYINT') AS DegreeOfSalesUncertainty,
        sales.try_variant_get(JSONFIELD, '$["InvestmentSubCode"]', 'STRING') AS InvestmentSubCode,
        sales.try_variant_get(JSONFIELD, '$["Device1Code"]', 'STRING') AS Device1Code,
        sales.try_variant_get(JSONFIELD, '$["Device1Name"]', 'STRING') AS Device1Name,
        sales.try_variant_get(JSONFIELD, '$["Device2Code"]', 'STRING') AS Device2Code,
        sales.try_variant_get(JSONFIELD, '$["Device2Name"]', 'STRING') AS Device2Name,
        sales.try_variant_get(JSONFIELD, '$["IsIntel"]', 'STRING') AS IsIntel,
        sales.try_variant_get(JSONFIELD, '$["SourceType"]', 'STRING') AS SourceType,
        TO_TIMESTAMP_NTZ(TRIM(sales.try_variant_get(JSONFIELD, '$["FileDate"]', 'STRING'),'/Date()/')) as FileDate
        FROM {{ source("FILE", "GSUSSALESHISTORY") }} sales
        )
,transform_data as
(
    SELECT
        source_data.ACCOUNTCODE,
        source_data.ACCOUNTNAME,
        source_data.AREA,
        source_data.AREANAME,
        source_data.BACKUP,
        source_data.BUSINESSUNITCODE,
        source_data.BUSINESSUNITNAME,
        source_data.CSTFLAG,
        source_data.CUSTOMCLEARENCEDATE,
        source_data.CUSTOMERCODE,
        source_data.CUSTOMERNAME,
        source_data.DEGREEOFSALESUNCERTAINTY,
        source_data.DELIVERYDATE,
        source_data.DEVICE1CODE,
        source_data.DEVICE1NAME,
        source_data.DEVICE2CODE,
        source_data.DEVICE2NAME,
        source_data.DIRECTMARGIN,
        source_data.DIRECTMARGIN100M,
        source_data.DISTRIBUTIONFLAG,
        source_data.ENDUSERCODE,
        source_data.ENDUSERNAME,
        source_data.EUROPEREQUESTDATE,
        IFNULL(source_data.FILEDATE,_FILEDATE) AS FileDate,
        source_data.FISCALYEAR,
        source_data.INVESTMENTCODE,
        source_data.INVESTMENTSUBCODE,
        source_data.ISINTEL,
        source_data.KA,
        source_data.LEVEL,
        source_data.LEVEL2,
        source_data.LOANFLAG,
        source_data.MACHINESERIALNUMBER,
        source_data.ONDOCKDATE,
        source_data.OPPORTUNITY,
        source_data.PROCESSOFRECORD,
        source_data.PRODUCTNAME,
        source_data.QUANTITY,
        source_data.QUARTER,
        source_data.SALESAMOUNT,
        source_data.SALESAMOUNT100M,
        source_data.SALESCATEGORYCODE,
        source_data.SALESCATEGORYNAME,
        source_data.SALESDATE,
        source_data.SALESMONTH,
        source_data.SALESORDERNUMBER,
        source_data.SOURCETYPE,
        source_data.SUBBUSINESSUNITNAME ,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH -- Adds column to table on full refresh.
        FROM source_data
        )
,type_data as
(
    select
        cast(FISCALYEAR as VARCHAR(16777216)) as FISCALYEAR,
        cast(QUARTER as VARCHAR(16777216)) as QUARTER,
        cast(SALESMONTH as TIMESTAMP_NTZ) as SALESMONTH,
        cast(BUSINESSUNITCODE as VARCHAR(16777216)) as BUSINESSUNITCODE,
        cast(KA as VARCHAR(16777216)) as KA,
        cast(BUSINESSUNITNAME as VARCHAR(16777216)) as BUSINESSUNITNAME,
        cast(SUBBUSINESSUNITNAME as VARCHAR(16777216)) as SUBBUSINESSUNITNAME,
        cast(SALESORDERNUMBER as VARCHAR(16777216)) as SALESORDERNUMBER,
        cast(ACCOUNTCODE as VARCHAR(16777216)) as ACCOUNTCODE,
        cast(ACCOUNTNAME as VARCHAR(16777216)) as ACCOUNTNAME,
        cast(CUSTOMERCODE as VARCHAR(16777216)) as CUSTOMERCODE,
        cast(CUSTOMERNAME as VARCHAR(16777216)) as CUSTOMERNAME,
        cast(ENDUSERCODE as VARCHAR(16777216)) as ENDUSERCODE,
        cast(ENDUSERNAME as VARCHAR(16777216)) as ENDUSERNAME,
        cast(OPPORTUNITY as VARCHAR(16777216)) as OPPORTUNITY,
        cast(PRODUCTNAME as VARCHAR(16777216)) as PRODUCTNAME,
        cast(LEVEL as NUMBER(38,0)) as LEVEL,
        cast(LEVEL2 as NUMBER(38,0)) as LEVEL2,
        cast(SALESAMOUNT as NUMBER(38,0)) as SALESAMOUNT,
        cast(DIRECTMARGIN as NUMBER(38,0)) as DIRECTMARGIN,
        cast(SALESAMOUNT100M as NUMBER(38,0)) as SALESAMOUNT100M,
        cast(DIRECTMARGIN100M as NUMBER(38,0)) as DIRECTMARGIN100M,
        cast(QUANTITY as NUMBER(38,0)) as QUANTITY,
        cast(EUROPEREQUESTDATE as TIMESTAMP_NTZ) as EUROPEREQUESTDATE,
        cast(DELIVERYDATE as TIMESTAMP_NTZ) as DELIVERYDATE,
        cast(CUSTOMCLEARENCEDATE as TIMESTAMP_NTZ) as CUSTOMCLEARENCEDATE,
        cast(ONDOCKDATE as TIMESTAMP_NTZ) as ONDOCKDATE,
        cast(SALESDATE as TIMESTAMP_NTZ) as SALESDATE,
        cast(MACHINESERIALNUMBER as VARCHAR(16777216)) as MACHINESERIALNUMBER,
        cast(SALESCATEGORYCODE as VARCHAR(16777216)) as SALESCATEGORYCODE,
        cast(SALESCATEGORYNAME as VARCHAR(16777216)) as SALESCATEGORYNAME,
        cast(AREA as VARCHAR(16777216)) as AREA,
        cast(AREANAME as VARCHAR(16777216)) as AREANAME,
        cast(DISTRIBUTIONFLAG as VARCHAR(16777216)) as DISTRIBUTIONFLAG,
        cast(LOANFLAG as VARCHAR(16777216)) as LOANFLAG,
        cast(CSTFLAG as VARCHAR(16777216)) as CSTFLAG,
        cast(INVESTMENTCODE as VARCHAR(16777216)) as INVESTMENTCODE,
        cast(PROCESSOFRECORD as NUMBER(38,0)) as PROCESSOFRECORD,
        cast(BACKUP as NUMBER(38,0)) as BACKUP,
        cast(DEGREEOFSALESUNCERTAINTY as NUMBER(38,0)) as DEGREEOFSALESUNCERTAINTY,
        cast(INVESTMENTSUBCODE as VARCHAR(16777216)) as INVESTMENTSUBCODE,
        cast(DEVICE1CODE as VARCHAR(16777216)) as DEVICE1CODE,
        cast(DEVICE1NAME as VARCHAR(16777216)) as DEVICE1NAME,
        cast(DEVICE2CODE as VARCHAR(16777216)) as DEVICE2CODE,
        cast(DEVICE2NAME as VARCHAR(16777216)) as DEVICE2NAME,
        cast(ISINTEL as VARCHAR(16777216)) as ISINTEL,
        cast(SOURCETYPE as VARCHAR(16777216)) as SOURCETYPE,
        cast(FileDate as Timestamp_NTZ) as FileDate,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH
    from transform_data
    )
select * from type_data