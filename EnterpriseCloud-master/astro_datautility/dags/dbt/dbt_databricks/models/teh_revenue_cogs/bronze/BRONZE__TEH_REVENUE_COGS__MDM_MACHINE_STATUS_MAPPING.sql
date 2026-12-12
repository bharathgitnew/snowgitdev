/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\Machine_Status_Mapping__MDM_Machine_Status_Mapping.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\Machine_Status_Mapping.SQL 
-materialized incremental
-alias Machine_Status_Mapping 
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
    alias='MDM_MACHINE_STATUS_MAPPING',
    unique_key = ['Status_Key']
) }}


with source_data as 
(
    SELECT 
        _Filename,
        _Filedate,
        try_variant_get(JSONFIELD, '$["Status Key"]', 'DECIMAL(38,9)') AS Status_Key, 
        try_variant_get(JSONFIELD, '$["Machine Status"]', 'STRING') AS Machine_Status, 
        try_variant_get(JSONFIELD, '$["Expired Flag"]', 'STRING') AS Expired_Flag, 
        try_variant_get(JSONFIELD, '$["Eval Flag"]', 'STRING') AS Eval_Flag, 
        try_variant_get(JSONFIELD, '$["Install Base Status"]', 'STRING') AS Install_Base_Status, 
        try_variant_get(JSONFIELD, '$["Status Sort"]', 'DECIMAL(38,9)') AS Status_Sort 
        FROM {{ source("MDM", "MACHINE_STATUS_MAPPING") }} 
        WHERE _FileDate = (SELECT MAX(_FileDate) FROM {{ source("MDM", "MACHINE_STATUS_MAPPING") }}) 
        )
,transform_data as
(
    SELECT 
        _Filedate as _FILEDATE,
        _Filename as _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        source_data.STATUS_KEY AS Status_Key, 
        source_data.MACHINE_STATUS AS Machine_Status, 
        source_data.EXPIRED_FLAG AS Expired_Flag, 
        source_data.EVAL_FLAG AS Eval_Flag, 
        source_data.INSTALL_BASE_STATUS AS Install_Base_Status, 
        source_data.STATUS_SORT AS Status_Sort        
        FROM source_data
        )
,type_data as 
(
    select
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        cast(STATUS_KEY as NUMBER(38,0)) as STATUS_KEY,
        cast(MACHINE_STATUS as VARCHAR(16777216)) as MACHINE_STATUS,
        cast(EXPIRED_FLAG as VARCHAR(16777216)) as EXPIRED_FLAG,
        cast(EVAL_FLAG as VARCHAR(16777216)) as EVAL_FLAG,
        cast(INSTALL_BASE_STATUS as VARCHAR(16777216)) as INSTALL_BASE_STATUS,
        cast(STATUS_SORT as NUMBER(38,0)) as STATUS_SORT
    from transform_data
    )
select * from type_data