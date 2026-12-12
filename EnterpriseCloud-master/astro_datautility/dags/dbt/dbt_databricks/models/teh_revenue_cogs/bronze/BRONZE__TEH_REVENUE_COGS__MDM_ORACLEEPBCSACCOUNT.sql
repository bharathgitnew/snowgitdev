/**********************************
File built from dbtConvert.ps1
parameters:
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\OracleEPBCSAccount.SQL
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\OracleEPBCSAccount.SQL
-materialized incremental
-alias OracleEPBCSAccount
-incremental_strategy merge
-envVariable <<LZ>>
-sourceSchema MDM
-sourceDatabase LZ_DEV
-useDistinct no
model file generated on: 1/17/2022 7:25:00 PM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='MDM_ORACLEEPBCSACCOUNT',
    unique_key = ['OracleAccountId']
) }}


with source_data as
(
    SELECT
          _Filename as _Filename
         ,_Filedate as _Filedate
         ,try_variant_get(JSONFIELD, '$["Code"]', 'STRING') AS OracleAccountId
         ,try_variant_get(JSONFIELD, '$["Name"]', 'STRING') AS OracleAccountName
         ,try_variant_get(JSONFIELD, '$["Oracle EPBCS Account Name in DW"]', 'STRING') AS OracleEPBCSAccountNumberInDW
         ,try_variant_get(JSONFIELD, '$["Oracle EPBCS Account Name in DW"]', 'STRING') AS OracleEPBCSAccountNameInDW
         ,try_variant_get(JSONFIELD, '$["Financial Account Group"]', 'STRING') AS FinancialAccountGroup
         ,try_variant_get(JSONFIELD, '$["Baan Account for Budget"]', 'STRING') AS BaanAccountForBudget
        FROM {{ source("MDM", "ORACLEEPBCSACCOUNT") }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("MDM", "ORACLEEPBCSACCOUNT") }})
        )
,transform_data as
(
    SELECT
        _Filedate as _Filedate,
        _Filename as _Filename,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        source_data.ORACLEACCOUNTID AS OracleAccountId,
        source_data.ORACLEACCOUNTNAME AS OracleAccountName,
        source_data.ORACLEEPBCSACCOUNTNUMBERINDW AS OracleEPBCSAccountNumberInDW,
        source_data.ORACLEEPBCSACCOUNTNAMEINDW AS OracleEPBCSAccountNameInDW,
        source_data.FINANCIALACCOUNTGROUP AS FinancialAccountGroup,
        source_data.BAANACCOUNTFORBUDGET AS BaanAccountForBudget        
        FROM source_data
        )
,type_data as
(
    select
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        cast(ORACLEACCOUNTID as VARCHAR(16777216)) as ORACLEACCOUNTID,
        cast(ORACLEACCOUNTNAME as VARCHAR(16777216)) as ORACLEACCOUNTNAME,
        cast(ORACLEEPBCSACCOUNTNUMBERINDW as VARCHAR(16777216)) as ORACLEEPBCSACCOUNTNUMBERINDW,
        cast(ORACLEEPBCSACCOUNTNAMEINDW as VARCHAR(16777216)) as ORACLEEPBCSACCOUNTNAMEINDW,
        cast(FINANCIALACCOUNTGROUP as VARCHAR(16777216)) as FINANCIALACCOUNTGROUP,
        cast(BAANACCOUNTFORBUDGET as VARCHAR(16777216)) as BAANACCOUNTFORBUDGET        
    from transform_data
    )
select * from type_data