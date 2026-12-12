/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Sources\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-Carma\DMGLIABILITYDISPTYPE__CARMA_DMGLIABILITYDISPTYPE.SQL 
-newFile C:\Sources\Repos\EnterpriseCloud\dbt\lz_to_ods\models\carma\DMG_LIABILITY_DISP_TYPE.SQL 
-materialized incremental
-alias DMG_LIABILITY_DISP_TYPE 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema CARMA
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/10/2022 2:23:24 PM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='CARMA_DMG_LIABILITY_DISP_TYPE',
    unique_key = ['DMG_LIABILITY_DISP_TYPE_ID']
) }}


with source_data as 
(
    SELECT
        _FILENAME,
        _FILEDATE,
        try_variant_get(JSONFIELD, '$["dmg_liability_disp_type_id"]', 'DECIMAL(38,9)') AS dmg_liability_disp_type_id, 
         try_variant_get(JSONFIELD, '$["name"]', 'STRING')  AS name, 
         try_variant_get(JSONFIELD, '$["description"]', 'STRING')  AS description, 
         try_variant_get(JSONFIELD, '$["sort_order"]', 'DECIMAL(38,9)') AS sort_order, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["inactive_dt"]', 'STRING') ,'/Date()/')) AS inactive_dt, 
         try_variant_get(JSONFIELD, '$["active"]', 'DECIMAL(38,9)') AS active  
        FROM {{ source("CARMA", "DMG_LIABILITY_DISP_TYPE") }} as s  
        WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source("CARMA", "DMG_LIABILITY_DISP_TYPE") }} as c 
                                                where s.try_variant_get(JSONFIELD, '$["dmg_liability_disp_type_id"]', 'DECIMAL(38,9)') = c.try_variant_get(JSONFIELD, '$["dmg_liability_disp_type_id"]', 'DECIMAL(38,9)')) 
        )
,transform_data as
(
    SELECT 
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        source_data.DMG_LIABILITY_DISP_TYPE_ID AS DMG_LIABILITY_DISP_TYPE_ID, 
        source_data.NAME AS NAME, 
        source_data.DESCRIPTION AS DESCRIPTION, 
        source_data.SORT_ORDER AS SORT_ORDER, 
        source_data.INACTIVE_DT AS INACTIVE_DT, 
        source_data.ACTIVE AS ACTIVE
        FROM source_data
        )
,type_data as 
(
    select
        CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        CAST(_AUDIT_LOG_ID as VARCHAR(128)) as _AUDIT_LOG_ID,
        CAST(_ROW_HASH as VARCHAR(128)) as _ROW_HASH,
        cast(DMG_LIABILITY_DISP_TYPE_ID as NUMBER(38,0)) as DMG_LIABILITY_DISP_TYPE_ID,
        cast(NAME as VARCHAR(16777216)) as NAME,
        cast(DESCRIPTION as VARCHAR(16777216)) as DESCRIPTION,
        cast(SORT_ORDER as NUMBER(38,0)) as SORT_ORDER,
        cast(INACTIVE_DT as TIMESTAMP_NTZ) as INACTIVE_DT,
        cast(ACTIVE as NUMBER(38,0)) as ACTIVE
    from transform_data
    )
select * from type_data