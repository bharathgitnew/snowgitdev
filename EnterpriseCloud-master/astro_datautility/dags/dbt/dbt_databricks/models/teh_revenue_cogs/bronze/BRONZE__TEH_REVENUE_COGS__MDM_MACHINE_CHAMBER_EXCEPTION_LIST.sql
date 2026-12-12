/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\Machine_Chamber_Exception__MDM_Machine_Chamber.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\Machine_Chamber_Exception_List.SQL 
-materialized incremental
-alias Machine_Chamber_Exception_List 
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
    alias='MDM_MACHINE_CHAMBER_EXCEPTION_LIST',
    unique_key = ['SN']
) }}


with source_data as 
(
    SELECT 
        _Filename,
        _Filedate,
        try_variant_get(JSONFIELD, '$["SN"]', 'STRING') AS SN, 
        try_variant_get(JSONFIELD, '$["BU"]', 'STRING') AS BU, 
        try_variant_get(JSONFIELD, '$["WISDOM Parent SN"]', 'STRING') AS WISDOM_Parent_SN, 
        try_variant_get(JSONFIELD, '$["Exception Reason"]', 'STRING') AS Exception_Reason, 
        try_variant_get(JSONFIELD, '$["Last Verification Date"]', 'STRING') AS Last_Verification_Date 
        FROM {{ source("MDM", "MACHINE_CHAMBER_EXCEPTION_LIST") }} 
        WHERE _FileDate = (SELECT MAX(_FileDate) FROM {{ source("MDM", "MACHINE_CHAMBER_EXCEPTION_LIST") }}) 
        )
,transform_data as
(
    SELECT 
        _Filedate as _FILEDATE,
        _Filename as _FILENAME,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        source_data.SN AS SN, 
        source_data.BU AS BU, 
        source_data.WISDOM_PARENT_SN AS WISDOM_Parent_SN, 
        source_data.EXCEPTION_REASON AS Exception_Reason, 
        TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.LAST_VERIFICATION_DATE , '/Date(' , '' ) , ')/' , '' ) ) AS Last_Verification_Date
        FROM source_data
        )
,type_data as 
(
    select
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        cast(SN as VARCHAR(16777216)) as SN,
        cast(BU as VARCHAR(16777216)) as BU,
        cast(WISDOM_PARENT_SN as VARCHAR(16777216)) as WISDOM_PARENT_SN,
        cast(EXCEPTION_REASON as VARCHAR(16777216)) as EXCEPTION_REASON,
        cast(LAST_VERIFICATION_DATE as TIMESTAMP_NTZ) as LAST_VERIFICATION_DATE        
    from transform_data
    )
select * from type_data