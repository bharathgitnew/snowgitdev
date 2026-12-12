{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='TEACOMMON_DEPARTMENTS'
) }}


with source_data as
(
    SELECT  
        _Filedate as _Filedate,    
        _Filename as _Filename,       
        try_variant_get(JSONFIELD, '$["companyid"]', 'STRING') AS companyid,
        try_variant_get(JSONFIELD, '$["deptcode"]', 'STRING') AS deptcode,
        try_variant_get(JSONFIELD, '$["description"]', 'STRING') AS description,
        try_variant_get(JSONFIELD, '$["abbreviation"]', 'STRING') AS abbreviation
    FROM {{ source("TEACOMMON", "DEPARTMENTS") }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TEACOMMON", "DEPARTMENTS") }})
            )
,transform_data as
(
    SELECT 
        _Filedate,
        _Filename,        
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        companyid,
        deptcode,
        description,
        abbreviation 
    FROM source_data
          )
,type_data as
(
    SELECT 
        CAST(_Filedate AS TIMESTAMP_NTZ) AS _Filedate,
        CAST(_Filename AS VARCHAR(16777216)) AS _Filename,        
        CAST(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        CAST(_ROW_HASH as varchar(128)) as _ROW_HASH,
        CAST(companyid AS VARCHAR(16777216)) AS companyid,
        CAST(deptcode AS VARCHAR(16777216)) AS deptcode,
        CAST(description AS VARCHAR(16777216)) AS description,
        CAST(abbreviation AS VARCHAR(16777216)) AS abbreviation        
    FROM transform_data
        )
select * from type_data