/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\TimecardPaycode__MDM_TimecardPaycode.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\TimecardPaycode.SQL 
-materialized incremental
-alias TimecardPaycode 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema MDM
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/17/2022 7:25:01 PM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='MDM_TIMECARDPAYCODE',
    unique_key = ['ID']
) }}


with source_data as 
(
    SELECT 
        _FILEDATE,
        _FILENAME,
        try_variant_get(JSONFIELD, '$["ID"]', 'DECIMAL(38,9)') AS ID, 
        try_variant_get(JSONFIELD, '$["Name"]', 'STRING') AS Name, 
        try_variant_get(JSONFIELD, '$["Code"]', 'STRING') AS Code, 
        try_variant_get(JSONFIELD, '$["Description"]', 'STRING') AS Description 
        FROM {{ source("MDM", "TIMECARDPAYCODE") }} 
		WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("MDM", "TIMECARDPAYCODE") }}) 
        )
,transform_data as
(
    SELECT 
        source_data._FILEDATE,
        source_data._FILENAME,
        source_data.ID AS ID, 
        source_data.NAME AS Name, 
        source_data.CODE AS Code, 
        source_data.DESCRIPTION AS Description, 
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH -- Adds column to table on full refresh.  
        FROM source_data
        )
,type_data as 
(
    select
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID as _AUDIT_LOG_ID,
        _ROW_HASH as _ROW_HASH,
        cast(ID as NUMBER(38,0)) as ID,
        NAME as NAME,
        CODE as CODE,
        DESCRIPTION as DESCRIPTION
    from transform_data
    )
select * from type_data