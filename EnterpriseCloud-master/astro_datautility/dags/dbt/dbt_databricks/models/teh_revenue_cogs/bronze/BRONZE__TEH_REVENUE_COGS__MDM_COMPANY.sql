/**********************************
File built from dbtConvert.ps1
parameters:
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\Company.SQL
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\Company.SQL
-materialized incremental
-alias Company
-incremental_strategy merge
-envVariable <<LZ>>
-sourceSchema MDM
-sourceDatabase LZ_DEV
-useDistinct no
model file generated on: 1/17/2022 7:24:59 PM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='MDM_COMPANY',
    unique_key = ['COMPANYCODE']
) }}


with source_data as
(
    SELECT
          _Filename as _Filename
         ,_Filedate as _Filedate
         ,try_variant_get(JSONFIELD, '$["Code"]', 'STRING') AS CompanyCode
         ,try_variant_get(JSONFIELD, '$["Name"]', 'STRING') AS CompanyName
         ,try_variant_get(JSONFIELD, '$["CompanyLongName"]', 'STRING') AS LongName
         ,try_variant_get(JSONFIELD, '$["CompanyActiveIndicator"]', 'STRING') AS ActiveIndicator
        FROM {{ source("MDM", "COMPANY") }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("MDM", "COMPANY") }})
        )
,transform_data as
(
    SELECT
        _Filedate as _Filedate,
        _Filename as _Filename,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        source_data.COMPANYCODE AS COMPANYCODE,
        source_data.COMPANYNAME AS COMPANYNAME,
        source_data.LONGNAME AS LONGNAME,
        source_data.ACTIVEINDICATOR AS ACTIVEINDICATOR        
        FROM source_data
        )
,type_data as
(
    select
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        cast(COMPANYCODE as VARCHAR(16777216)) as COMPANYCODE,
        cast(COMPANYNAME as VARCHAR(16777216)) as COMPANYNAME,
        cast(LONGNAME as VARCHAR(16777216)) as LONGNAME,
        cast(ACTIVEINDICATOR as VARCHAR(16777216)) as ACTIVEINDICATOR
    from transform_data
    )
select * from type_data