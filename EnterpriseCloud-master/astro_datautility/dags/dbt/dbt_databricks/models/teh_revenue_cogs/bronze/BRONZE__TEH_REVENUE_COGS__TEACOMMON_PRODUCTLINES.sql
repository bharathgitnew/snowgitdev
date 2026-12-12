{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='TEACOMMON_PRODUCTLINES'
) }}


with source_data as
(
    SELECT      
        _Filename as _Filename,
        _Filedate as _Filedate,
        try_variant_get(JSONFIELD, '$["CompanyID"]', 'STRING') AS CompanyID,
        try_variant_get(JSONFIELD, '$["ProdLineCode"]', 'STRING') AS ProdLineCode,
        try_variant_get(JSONFIELD, '$["Description"]', 'STRING') AS Description

    FROM {{ source("TEACOMMON", "PRODUCTLINES") }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TEACOMMON", "PRODUCTLINES") }})
            )
,transform_data as
(
    SELECT 
        _Filedate,
        _Filename,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        CompanyID,
        ProdLineCode,
        Description        
    FROM source_data
          )
,type_data as
(
    SELECT 
        cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
		cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
		cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        CAST(CompanyID AS VARCHAR(16777216)) AS CompanyID,
        CAST(ProdLineCode AS VARCHAR(16777216)) AS ProdLineCode,
        CAST(Description AS VARCHAR(16777216)) AS Description
    FROM transform_data
        )
select * from type_data