/**********************************
File built from dbtConvert.ps1
parameters:
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-TEACommon\Employee.SQL
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\teacommon\EMPLOYEE.SQL
-materialized incremental
-alias EMPLOYEE
-incremental_strategy merge
-envVariable <<LZ>>
-sourceSchema TEACOMMON
-sourceDatabase LZ_DEV
-useDistinct no
model file generated on: 1/13/2022 1:04:00 AM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='TEACOMMON_EMPLOYEE',
    unique_key = ['EmployeeID']
) }}


with source_data as
(
    SELECT distinct
           Employee._Filename as _Filename
          ,Employee._Filedate as _Filedate
          ,try_variant_get(JSONFIELD, '$["CompanyID"]', 'STRING') AS CompanyID
          ,try_variant_get(JSONFIELD, '$["EmployeeID"]', 'STRING') AS EmployeeID
          ,try_variant_get(JSONFIELD, '$["ADPCompany"]', 'STRING') AS ADPCompany
          ,try_variant_get(JSONFIELD, '$["ADPPersonID"]', 'STRING') AS ADPPersonID
          ,try_variant_get(JSONFIELD, '$["Active"]', 'STRING') AS Active
          ,try_variant_get(JSONFIELD, '$["EmployeeType"]', 'INTEGER') AS EmployeeType
          ,try_variant_get(JSONFIELD, '$["FirstName"]', 'STRING') AS FirstName
          ,try_variant_get(JSONFIELD, '$["LastName"]', 'STRING') AS LastName
          ,try_variant_get(JSONFIELD, '$["NameUsed"]', 'STRING') AS NameUsed
          ,try_variant_get(JSONFIELD, '$["ADPPosnID"]', 'STRING') AS ADPPosnID
          ,try_variant_get(JSONFIELD, '$["JobCode"]', 'STRING') AS JobCode
          ,try_variant_get(JSONFIELD, '$["JobTitle"]', 'STRING') AS JobTitle
          ,try_variant_get(JSONFIELD, '$["Email"]', 'STRING') AS Email
          ,try_variant_get(JSONFIELD, '$["SupervisorID"]', 'STRING') AS SupervisorID
          ,try_variant_get(JSONFIELD, '$["DeptCode"]', 'STRING') AS DeptCode
          ,try_variant_get(JSONFIELD, '$["ProdLineCode"]', 'STRING') AS ProdLineCode
          ,try_variant_get(JSONFIELD, '$["LocationCode"]', 'STRING') AS LocationCode
          ,try_variant_get(JSONFIELD, '$["State"]', 'STRING') AS State
          ,try_variant_get(JSONFIELD, '$["MailStop"]', 'STRING') AS MailStop
          ,try_variant_get(JSONFIELD, '$["OffcPhone"]', 'STRING') AS OffcPhone
          ,try_variant_get(JSONFIELD, '$["OffcExt"]', 'STRING') AS OffcExt
          ,try_variant_get(JSONFIELD, '$["OffcPagerModel"]', 'STRING') AS OffcPagerModel
          ,try_variant_get(JSONFIELD, '$["OffcPager"]', 'STRING') AS OffcPager
          ,try_variant_get(JSONFIELD, '$["OffcPin"]', 'STRING') AS OffcPin
          ,try_variant_get(JSONFIELD, '$["OffcPageCovArea"]', 'STRING') AS OffcPageCovArea
          ,try_variant_get(JSONFIELD, '$["OffcDispatch"]', 'STRING') AS OffcDispatch
          ,try_variant_get(JSONFIELD, '$["OffcFax"]', 'STRING') AS OffcFax
          ,try_variant_get(JSONFIELD, '$["OffcPagerEmail"]', 'STRING') AS OffcPagerEmail
          ,try_variant_get(JSONFIELD, '$["CustLocalPager"]', 'STRING') AS CustLocalPager
          ,try_variant_get(JSONFIELD, '$["CustLocalPin"]', 'STRING') AS CustLocalPin
          ,try_variant_get(JSONFIELD, '$["MobilePhone"]', 'STRING') AS MobilePhone
          ,try_variant_get(JSONFIELD, '$["Seniority_Date"]', 'STRING') AS SeniorityDate
          ,try_variant_get(JSONFIELD, '$["FTE"]', 'STRING') AS FTE
          ,try_variant_get(JSONFIELD, '$["DateHire"]', 'STRING') AS HireDate
          ,try_variant_get(JSONFIELD, '$["DateTerm"]', 'STRING') AS TermDate
          ,try_variant_get(JSONFIELD, '$["SalaryExempt"]', 'STRING') AS SalaryExempt
          ,try_variant_get(JSONFIELD, '$["PreferredLanguage"]', 'STRING') AS PreferredLanguage
          ,try_variant_get(JSONFIELD, '$["FleetAuto"]', 'STRING') AS FleetAuto
          ,try_variant_get(JSONFIELD, '$["Kronos_AccrualCode"]', 'STRING') AS Kronos_AccrualCode
          ,try_variant_get(JSONFIELD, '$["Kronos_PayRule"]', 'STRING') AS Kronos_PayRule
          ,try_variant_get(JSONFIELD, '$["Kronos_WorkRule"]', 'STRING') AS Kronos_WorkRule
          ,try_variant_get(JSONFIELD, '$["Kronos_AccessCode"]', 'STRING') AS Kronos_AccessCode
          ,try_variant_get(JSONFIELD, '$["Kronos_LaborLevel"]', 'STRING') AS Kronos_LaborLevel
          ,try_variant_get(JSONFIELD, '$["Kronos_PayCodeDataAccess"]', 'STRING') AS Kronos_PayCodeDataAccess
          ,try_variant_get(JSONFIELD, '$["Kronos_DisplayProfile"]', 'STRING') AS Kronos_DisplayProfile
          ,try_variant_get(JSONFIELD, '$["NTDomain"]', 'STRING') AS NTDomain
          ,try_variant_get(JSONFIELD, '$["NTLogin"]', 'STRING') AS NTLogin
          ,try_variant_get(JSONFIELD, '$["Project"]', 'STRING') AS Project
          ,try_variant_get(JSONFIELD, '$["LastUpdated"]', 'STRING') AS LastUpdated
          ,try_variant_get(JSONFIELD, '$["LastUpdatedBy"]', 'STRING') AS LastUpdatedBy
          ,try_variant_get(JSONFIELD, '$["MiddleInitial"]', 'STRING') AS MiddleInitial
          ,try_variant_get(JSONFIELD, '$["Suffix"]', 'STRING') AS Suffix
          ,try_variant_get(JSONFIELD, '$["RehireDate"]', 'STRING') AS RehireDate
          ,try_variant_get(JSONFIELD, '$["isManager"]', 'STRING') AS isManager
          ,try_variant_get(JSONFIELD, '$["Status_Code"]', 'STRING') AS StatusCode
          ,try_variant_get(JSONFIELD, '$["HRRep"]', 'STRING') AS HRRep
          ,try_variant_get(JSONFIELD, '$["WorkGroup"]', 'STRING') AS WorkGroup
          ,try_variant_get(JSONFIELD, '$["BUMgr"]', 'STRING') AS BUMgr
          ,try_variant_get(JSONFIELD, '$["EEType"]', 'STRING') AS EEType
          ,try_variant_get(JSONFIELD, '$["WFH"]', 'STRING') AS WFH
          ,try_variant_get(JSONFIELD, '$["inactive"]', 'STRING') AS inactive
          ,try_variant_get(JSONFIELD, '$["VendorName"]', 'STRING') AS VendorName
          ,try_variant_get(JSONFIELD, '$["Job_Family"]', 'STRING') AS Job_Family
          ,try_variant_get(JSONFIELD, '$["SupervisoryOrg"]', 'STRING') AS SupervisoryOrg
          ,try_variant_get(JSONFIELD, '$["Function1"]', 'STRING') AS Function1
          ,try_variant_get(JSONFIELD, '$["CostCenter"]', 'STRING') AS CostCenter
          ,try_variant_get(JSONFIELD, '$["CoCode"]', 'STRING') AS CoCode
          ,try_variant_get(JSONFIELD, '$["StdHier"]', 'STRING') AS StdHier
          ,try_variant_get(JSONFIELD, '$["OldDeptCode"]', 'STRING') AS OldDeptCode
          ,try_variant_get(JSONFIELD, '$["OldProdLineCode"]', 'STRING') AS OldProdLineCode
        FROM {{ source("TEACOMMON", "EMPLOYEE") }}  AS Employee
        WHERE Employee._Filedate = (SELECT MAX(_FileDate) FROM {{ source("TEACOMMON", "EMPLOYEE") }})
        AND  1=1 
        QUALIFY ROW_NUMBER() OVER (PARTITION BY EmployeeId ORDER BY CASE WHEN try_variant_get(JSONFIELD, '$["Active"]', 'BOOLEAN') THEN 0 ELSE 1 END, LastUpdated DESC, COALESCE(TermDate,'/Date(9999999999999)/') DESC) = 1
        )
,transform_data as
(
    SELECT
        source_data.COMPANYID AS CompanyID,
        source_data.EMPLOYEEID AS EmployeeID,
        source_data.ADPCOMPANY AS ADPCompany,
        source_data.ADPPERSONID AS ADP_Person_ID,
        source_data.ACTIVE AS Active,
        source_data.EMPLOYEETYPE AS EmployeeType,
        source_data.FIRSTNAME AS FirstName,
        source_data.LASTNAME AS LastName,
        source_data.NAMEUSED AS NameUsed,
        source_data.ADPPOSNID AS ADP_Posn_ID,
        source_data.JOBCODE AS JobCode,
        source_data.JOBTITLE AS JobTitle,
        source_data.EMAIL AS Email,
        source_data.SUPERVISORID AS SupervisorID,
        source_data.DEPTCODE AS DeptCode,
        source_data.PRODLINECODE AS ProdLineCode,
        source_data.LOCATIONCODE AS LocationCode,
        source_data.STATE AS State,
        source_data.MAILSTOP AS MailStop,
        source_data.OFFCPHONE AS OffcPhone,
        source_data.OFFCEXT AS OffcExt,
        source_data.OFFCPAGERMODEL AS OffcPagerModel,
        source_data.OFFCPAGER AS OffcPager,
        source_data.OFFCPIN AS OffcPin,
        source_data.OFFCPAGECOVAREA AS OffcPageCovArea,
        source_data.OFFCDISPATCH AS OffcDispatch,
        source_data.OFFCFAX AS OffcFax,
        source_data.OFFCPAGEREMAIL AS OffcPagerEmail,
        source_data.CUSTLOCALPAGER AS CustLocalPager,
        source_data.CUSTLOCALPIN AS CustLocalPin,
        source_data.MOBILEPHONE AS MobilePhone,
        TO_DATE ( TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.SENIORITYDATE , '/Date(' , '' ) , ')/' , '' ) ) ) AS Seniority_Date,
        source_data.FTE AS FTE,
        TO_DATE ( TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.HIREDATE , '/Date(' , '' ) , ')/' , '' ) ) ) AS DateHire,
        TO_DATE ( TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.TERMDATE , '/Date(' , '' ) , ')/' , '' ) ) ) AS DateTerm,
        source_data.SALARYEXEMPT AS SalaryExempt,
        source_data.PREFERREDLANGUAGE AS PreferredLanguage,
        source_data.FLEETAUTO AS FleetAuto,
        source_data.KRONOS_ACCRUALCODE AS Kronos_Accrual_Code,
        source_data.KRONOS_PAYRULE AS Kronos_Pay_Rule,
        source_data.KRONOS_WORKRULE AS Kronos_Work_Rule,
        source_data.KRONOS_ACCESSCODE AS Kronos_Access_Code,
        source_data.KRONOS_LABORLEVEL AS Kronos_Labor_Level,
        source_data.KRONOS_PAYCODEDATAACCESS AS Kronos_Pay_Code_Data_Access,
        source_data.KRONOS_DISPLAYPROFILE AS Kronos_Display_Profile,
        source_data.NTDOMAIN AS NTDomain,
        source_data.NTLOGIN AS NTLogin,
        source_data.PROJECT AS Project,
        TO_DATE ( TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.LASTUPDATED , '/Date(' , '' ) , ')/' , '' ) ) ) AS LastUpdated,
        source_data.LASTUPDATEDBY AS LastUpdatedBy,
        source_data.MIDDLEINITIAL AS Middle_Initial,
        source_data.SUFFIX AS Suffix,
        TO_DATE ( TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.REHIREDATE , '/Date(' , '' ) , ')/' , '' ) ) ) AS RehireDate,
        source_data.ISMANAGER AS isManager,
        source_data.STATUSCODE AS Status_Code,
        source_data.HRREP AS HRRep,
        source_data.WORKGROUP AS WorkGroup,
        source_data.BUMGR AS BUMgr,
        source_data.EETYPE AS EEType,
        source_data.WFH AS WFH,
        source_data.INACTIVE AS inactive,
        source_data.VENDORNAME AS VendorName,
        source_data.JOB_FAMILY AS Job_Family,
        source_data.SUPERVISORYORG AS Supervisory_Org,
        source_data.FUNCTION1 AS Function1,
        source_data.COSTCENTER AS CostCenter,
        source_data.COCODE AS CoCode,
        source_data.STDHIER AS StdHier,
        source_data.OLDDEPTCODE AS OldDeptCode,
        source_data.OLDPRODLINECODE AS OldProdLineCode,
        source_data._Filename,
        source_data._Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH -- Adds column to table on full refresh.
        FROM source_data
        )
,type_data as
(
    select
        _Filedate as _FILEDATE,
        _Filename AS _FILENAME,
        _AUDIT_LOG_ID as _AUDIT_LOG_ID,
        _ROW_HASH as _ROW_HASH,
        COMPANYID as COMPANYID,
        EMPLOYEEID as EMPLOYEEID,
        ADPCOMPANY as ADPCOMPANY,
        ADP_PERSON_ID as ADP_PERSON_ID,
        ACTIVE as ACTIVE,
        cast(EMPLOYEETYPE as NUMBER(38,0)) as EMPLOYEETYPE,
        FIRSTNAME as FIRSTNAME,
        LASTNAME as LASTNAME,
        NAMEUSED as NAMEUSED,
        ADP_POSN_ID as ADP_POSN_ID,
        JOBCODE as JOBCODE,
        JOBTITLE as JOBTITLE,
        EMAIL as EMAIL,
        SUPERVISORID as SUPERVISORID,
        DEPTCODE as DEPTCODE,
        PRODLINECODE as PRODLINECODE,
        LOCATIONCODE as LOCATIONCODE,
        STATE as STATE,
        MAILSTOP as MAILSTOP,
        OFFCPHONE as OFFCPHONE,
        OFFCEXT as OFFCEXT,
        OFFCPAGERMODEL as OFFCPAGERMODEL,
        OFFCPAGER as OFFCPAGER,
        OFFCPIN as OFFCPIN,
        OFFCPAGECOVAREA as OFFCPAGECOVAREA,
        OFFCDISPATCH as OFFCDISPATCH,
        OFFCFAX as OFFCFAX,
        OFFCPAGEREMAIL as OFFCPAGEREMAIL,
        CUSTLOCALPAGER as CUSTLOCALPAGER,
        CUSTLOCALPIN as CUSTLOCALPIN,
        MOBILEPHONE as MOBILEPHONE,
        cast(SENIORITY_DATE as DATE) as SENIORITY_DATE,
        FTE as FTE,
        cast(DATEHIRE as DATE) as DATEHIRE,
        cast(DATETERM as DATE) as DATETERM,
        SALARYEXEMPT as SALARYEXEMPT,
        PREFERREDLANGUAGE as PREFERREDLANGUAGE,
        FLEETAUTO as FLEETAUTO,
        KRONOS_ACCRUAL_CODE as KRONOS_ACCRUAL_CODE,
        KRONOS_PAY_RULE as KRONOS_PAY_RULE,
        KRONOS_WORK_RULE as KRONOS_WORK_RULE,
        KRONOS_ACCESS_CODE as KRONOS_ACCESS_CODE,
        KRONOS_LABOR_LEVEL as KRONOS_LABOR_LEVEL,
        KRONOS_PAY_CODE_DATA_ACCESS as KRONOS_PAY_CODE_DATA_ACCESS,
        KRONOS_DISPLAY_PROFILE as KRONOS_DISPLAY_PROFILE,
        NTDOMAIN as NTDOMAIN,
        NTLOGIN as NTLOGIN,
        PROJECT as PROJECT,
        LASTUPDATED as LASTUPDATED,
        LASTUPDATEDBY as LASTUPDATEDBY,
        MIDDLE_INITIAL as MIDDLE_INITIAL,
        SUFFIX as SUFFIX,
        cast(REHIREDATE as DATE) as REHIREDATE,
        ISMANAGER as ISMANAGER,
        STATUS_CODE as STATUS_CODE,
        HRREP as HRREP,
        WORKGROUP as WORKGROUP,
        BUMGR as BUMGR,
        EETYPE as EETYPE,
        WFH as WFH,
        INACTIVE as INACTIVE,
        VENDORNAME as VENDORNAME,
        JOB_FAMILY as JOB_FAMILY,
        SUPERVISORY_ORG as SUPERVISORY_ORG,
        FUNCTION1 as FUNCTION1,
        COSTCENTER as COSTCENTER,
        COCODE as COCODE,
        STDHIER as STDHIER,
        OLDDEPTCODE as OLDDEPTCODE,
        OLDPRODLINECODE as OLDPRODLINECODE
    from transform_data
    )
select * from type_data