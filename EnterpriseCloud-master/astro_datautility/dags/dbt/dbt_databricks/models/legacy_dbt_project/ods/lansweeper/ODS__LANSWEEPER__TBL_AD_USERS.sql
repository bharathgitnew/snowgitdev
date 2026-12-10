/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-Lansweeper\TBL_AD_USERS__Lansweeper_tblADusers.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\lansweeper\TBL_AD_USERS.SQL 
-materialized incremental
-alias TBL_AD_USERS 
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
    alias='TBL_AD_USERS',
    unique_key = []
) }}


with source_data as 
(
    SELECT 
        _FILENAME 
        ,_FILEDATE 
        ,try_variant_get(JSONFIELD, '$["Username"]', 'STRING') AS Username 
        ,try_variant_get(JSONFIELD, '$["Userdomain"]', 'STRING') AS User_domain 
        ,try_variant_get(JSONFIELD, '$["Firstname"]', 'STRING') AS First_name 
        ,try_variant_get(JSONFIELD, '$["Lastname"]', 'STRING') AS Last_name 
        ,try_variant_get(JSONFIELD, '$["Name"]', 'STRING') AS Name 
        ,try_variant_get(JSONFIELD, '$["Displayname"]', 'STRING') AS Display_name 
        ,try_variant_get(JSONFIELD, '$["Description"]', 'STRING') AS Description 
        ,try_variant_get(JSONFIELD, '$["Office"]', 'STRING') AS Office 
        ,try_variant_get(JSONFIELD, '$["Telephone"]', 'STRING') AS Telephone 
        ,try_variant_get(JSONFIELD, '$["Fax"]', 'STRING') AS Fax 
        ,try_variant_get(JSONFIELD, '$["Mobile"]', 'STRING') AS Mobile 
        ,try_variant_get(JSONFIELD, '$["Street"]', 'STRING') AS Street 
        ,try_variant_get(JSONFIELD, '$["City"]', 'STRING') AS City 
        ,try_variant_get(JSONFIELD, '$["C"]', 'STRING') AS C 
        ,try_variant_get(JSONFIELD, '$["Zip"]', 'STRING') AS Zip 
        ,try_variant_get(JSONFIELD, '$["Country"]', 'STRING') AS Country 
        ,try_variant_get(JSONFIELD, '$["Countrycode"]', 'STRING') AS Country_code 
        ,try_variant_get(JSONFIELD, '$["UPN"]', 'STRING') AS UPN 
        ,try_variant_get(JSONFIELD, '$["Title"]', 'STRING') AS Title 
        ,try_variant_get(JSONFIELD, '$["Department"]', 'STRING') AS Department 
        ,try_variant_get(JSONFIELD, '$["Company"]', 'STRING') AS Company 
        ,try_variant_get(JSONFIELD, '$["email"]', 'STRING') AS email 
        ,try_variant_get(JSONFIELD, '$["OU"]', 'STRING') AS OU 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Lastchanged"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Last_changed 
        ,try_variant_get(JSONFIELD, '$["Picture"]', 'STRING') AS Picture 
        ,try_variant_get(JSONFIELD, '$["ADObjectID"]', 'DECIMAL(38,9)') AS AD_Object_ID 
        ,try_variant_get(JSONFIELD, '$["ManagerADObjectId"]', 'DECIMAL(38,9)') AS Manager_AD_Object_Id 
        ,try_variant_get(JSONFIELD, '$["HomePhone"]', 'STRING') AS Home_Phone 
        ,try_variant_get(JSONFIELD, '$["Pager"]', 'STRING') AS Pager 
        ,try_variant_get(JSONFIELD, '$["IpPhone"]', 'STRING') AS Ip_Phone 
        ,try_variant_get(JSONFIELD, '$["State"]', 'STRING') AS State 
        ,try_variant_get(JSONFIELD, '$["HomePage"]', 'STRING') AS Home_Page 
        ,try_variant_get(JSONFIELD, '$["HomeDirectory"]', 'STRING') AS Home_Directory 
        ,try_variant_get(JSONFIELD, '$["ProfilePath"]', 'STRING') AS Profile_Path 
        ,try_variant_get(JSONFIELD, '$["LogonScript"]', 'STRING') AS Logon_Script 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["whenCreated"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS when_Created 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["whenChanged"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS when_Changed 
        ,try_variant_get(JSONFIELD, '$["EmployeeID"]', 'STRING') AS Employee_ID 
        ,try_variant_get(JSONFIELD, '$["EmployeeNumber"]', 'STRING') AS Employee_Number 
        ,try_variant_get(JSONFIELD, '$["EmployeeType"]', 'STRING') AS Employee_Type 
        ,try_variant_get(JSONFIELD, '$["Info"]', 'STRING') AS Info 
        ,try_variant_get(JSONFIELD, '$["Division"]', 'STRING') AS Division 
        ,try_variant_get(JSONFIELD, '$["ADUserID"]', 'DECIMAL(38,9)') AS ADUser_ID 
        ,try_variant_get(JSONFIELD, '$["IsEnabled"]', 'DECIMAL(38,9)') AS Is_Enabled 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["ExpirationDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Expiration_Date 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["LockoutDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Lockout_Date 
        ,try_variant_get(JSONFIELD, '$["PasswordNeverExpires"]', 'DECIMAL(38,9)') AS Password_Never_Expires 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["PasswordLastSet"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Password_Last_Set 
        ,try_variant_get(JSONFIELD, '$["UserCannotChangePassword"]', 'DECIMAL(38,9)') AS User_Cannot_Change_Password 
        ,try_variant_get(JSONFIELD, '$["PasswordRequired"]', 'DECIMAL(38,9)') AS Password_Required 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["PasswordExpirationDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Password_Expiration_Date 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["PasswordChangeableDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Password_Changeable_Date 
        ,try_variant_get(JSONFIELD, '$["Initials"]', 'STRING') AS Initials 
        ,try_variant_get(JSONFIELD, '$["MiddleName"]', 'STRING') AS Middle_Name 
        ,try_variant_get(JSONFIELD, '$["PostOfficeBox"]', 'STRING') AS Post_Office_Box 
        ,REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["LastLogon"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Last_Logon 
        FROM {{ source("LANSWEEPER", "TBLADUSERS") }} 
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("LANSWEEPER", "TBLADUSERS") }}) 
        )
,transform_data as
(
    SELECT 
        source_data.ADUSER_ID, 
        source_data.AD_OBJECT_ID, 
        source_data.C, 
        source_data.CITY, 
        source_data.COMPANY, 
        source_data.COUNTRY, 
        source_data.COUNTRY_CODE, 
        source_data.DEPARTMENT, 
        source_data.DESCRIPTION, 
        source_data.DISPLAY_NAME, 
        source_data.DIVISION, 
        source_data.EMAIL, 
        source_data.EMPLOYEE_ID, 
        source_data.EMPLOYEE_NUMBER, 
        source_data.EMPLOYEE_TYPE, 
        source_data.EXPIRATION_DATE, 
        source_data.FAX, 
        source_data.FIRST_NAME, 
        source_data.HOME_DIRECTORY, 
        source_data.HOME_PAGE, 
        source_data.HOME_PHONE, 
        source_data.INFO, 
        source_data.INITIALS, 
        source_data.IP_PHONE, 
        source_data.IS_ENABLED, 
        source_data.LAST_CHANGED, 
        source_data.LAST_LOGON, 
        source_data.LAST_NAME, 
        source_data.LOCKOUT_DATE, 
        source_data.LOGON_SCRIPT, 
        source_data.MANAGER_AD_OBJECT_ID, 
        source_data.MIDDLE_NAME, 
        source_data.MOBILE, 
        source_data.NAME, 
        source_data.OFFICE, 
        source_data.OU, 
        source_data.PAGER, 
        source_data.PASSWORD_CHANGEABLE_DATE, 
        source_data.PASSWORD_EXPIRATION_DATE, 
        source_data.PASSWORD_LAST_SET, 
        source_data.PASSWORD_NEVER_EXPIRES, 
        source_data.PASSWORD_REQUIRED, 
        source_data.PICTURE, 
        source_data.POST_OFFICE_BOX, 
        source_data.PROFILE_PATH, 
        source_data.STATE, 
        source_data.STREET, 
        source_data.TELEPHONE, 
        source_data.TITLE, 
        source_data.UPN, 
        source_data.USERNAME, 
        source_data.USER_CANNOT_CHANGE_PASSWORD, 
        source_data.USER_DOMAIN, 
        source_data.WHEN_CHANGED, 
        source_data.WHEN_CREATED, 
        source_data.ZIP, 
        source_data._FILEDATE 
        ,'{{ invocation_id }}' AS AUDIT_LOG_ID 
        FROM source_data
        )
,type_data as 
(
    select
        cast(USERNAME as VARCHAR(16777216)) as USERNAME,
        cast(USER_DOMAIN as VARCHAR(16777216)) as USER_DOMAIN,
        cast(FIRST_NAME as VARCHAR(16777216)) as FIRST_NAME,
        cast(LAST_NAME as VARCHAR(16777216)) as LAST_NAME,
        cast(NAME as VARCHAR(16777216)) as NAME,
        cast(DISPLAY_NAME as VARCHAR(16777216)) as DISPLAY_NAME,
        cast(DESCRIPTION as VARCHAR(16777216)) as DESCRIPTION,
        cast(OFFICE as VARCHAR(16777216)) as OFFICE,
        cast(TELEPHONE as VARCHAR(16777216)) as TELEPHONE,
        cast(FAX as VARCHAR(16777216)) as FAX,
        cast(MOBILE as VARCHAR(16777216)) as MOBILE,
        cast(STREET as VARCHAR(16777216)) as STREET,
        cast(CITY as VARCHAR(16777216)) as CITY,
        cast(C as VARCHAR(16777216)) as C,
        cast(ZIP as VARCHAR(16777216)) as ZIP,
        cast(COUNTRY as VARCHAR(16777216)) as COUNTRY,
        cast(COUNTRY_CODE as VARCHAR(16777216)) as COUNTRY_CODE,
        cast(UPN as VARCHAR(16777216)) as UPN,
        cast(TITLE as VARCHAR(16777216)) as TITLE,
        cast(DEPARTMENT as VARCHAR(16777216)) as DEPARTMENT,
        cast(COMPANY as VARCHAR(16777216)) as COMPANY,
        cast(EMAIL as VARCHAR(16777216)) as EMAIL,
        cast(OU as VARCHAR(16777216)) as OU,
        cast(LAST_CHANGED as TIMESTAMP_NTZ) as LAST_CHANGED,
        cast(PICTURE as VARCHAR(16777216)) as PICTURE,
        cast(AD_OBJECT_ID as NUMBER(38,0)) as AD_OBJECT_ID,
        cast(MANAGER_AD_OBJECT_ID as NUMBER(38,0)) as MANAGER_AD_OBJECT_ID,
        cast(HOME_PHONE as VARCHAR(16777216)) as HOME_PHONE,
        cast(PAGER as VARCHAR(16777216)) as PAGER,
        cast(IP_PHONE as VARCHAR(16777216)) as IP_PHONE,
        cast(STATE as VARCHAR(16777216)) as STATE,
        cast(HOME_PAGE as VARCHAR(16777216)) as HOME_PAGE,
        cast(HOME_DIRECTORY as VARCHAR(16777216)) as HOME_DIRECTORY,
        cast(PROFILE_PATH as VARCHAR(16777216)) as PROFILE_PATH,
        cast(LOGON_SCRIPT as VARCHAR(16777216)) as LOGON_SCRIPT,
        cast(WHEN_CREATED as TIMESTAMP_NTZ) as WHEN_CREATED,
        cast(WHEN_CHANGED as TIMESTAMP_NTZ) as WHEN_CHANGED,
        cast(EMPLOYEE_ID as VARCHAR(16777216)) as EMPLOYEE_ID,
        cast(EMPLOYEE_NUMBER as VARCHAR(16777216)) as EMPLOYEE_NUMBER,
        cast(EMPLOYEE_TYPE as VARCHAR(16777216)) as EMPLOYEE_TYPE,
        cast(INFO as VARCHAR(16777216)) as INFO,
        cast(DIVISION as VARCHAR(16777216)) as DIVISION,
        cast(ADUSER_ID as NUMBER(38,0)) as ADUSER_ID,
        cast(IS_ENABLED as NUMBER(38,0)) as IS_ENABLED,
        cast(EXPIRATION_DATE as TIMESTAMP_NTZ) as EXPIRATION_DATE,
        cast(LOCKOUT_DATE as TIMESTAMP_NTZ) as LOCKOUT_DATE,
        cast(PASSWORD_NEVER_EXPIRES as NUMBER(38,0)) as PASSWORD_NEVER_EXPIRES,
        cast(PASSWORD_LAST_SET as TIMESTAMP_NTZ) as PASSWORD_LAST_SET,
        cast(USER_CANNOT_CHANGE_PASSWORD as NUMBER(38,0)) as USER_CANNOT_CHANGE_PASSWORD,
        cast(PASSWORD_REQUIRED as NUMBER(38,0)) as PASSWORD_REQUIRED,
        cast(PASSWORD_EXPIRATION_DATE as TIMESTAMP_NTZ) as PASSWORD_EXPIRATION_DATE,
        cast(PASSWORD_CHANGEABLE_DATE as TIMESTAMP_NTZ) as PASSWORD_CHANGEABLE_DATE,
        cast(INITIALS as VARCHAR(16777216)) as INITIALS,
        cast(MIDDLE_NAME as VARCHAR(16777216)) as MIDDLE_NAME,
        cast(POST_OFFICE_BOX as VARCHAR(16777216)) as POST_OFFICE_BOX,
        cast(LAST_LOGON as TIMESTAMP_NTZ) as LAST_LOGON,
        cast(_FILEDATE as TIMESTAMP_NTZ) as _FILEDATE,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID
    from transform_data
    )
select * from type_data