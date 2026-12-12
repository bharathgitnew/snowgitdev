{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='TEACOMMON_LOCATIONS'
) }}


with source_data as
(
    SELECT      
        _Filename as _Filename,
        _Filedate as _Filedate,
        try_variant_get(JSONFIELD, '$["CompanyID"]', 'STRING') AS CompanyID,
        try_variant_get(JSONFIELD, '$["LocationCode"]', 'STRING') AS LocationCode,
        try_variant_get(JSONFIELD, '$["Description"]', 'STRING') AS Description,
        try_variant_get(JSONFIELD, '$["Address1"]', 'STRING') AS Address1,
        try_variant_get(JSONFIELD, '$["Address2"]', 'STRING') AS Address2,
        try_variant_get(JSONFIELD, '$["City"]', 'STRING') AS City,
        try_variant_get(JSONFIELD, '$["StateProv"]', 'STRING') AS StateProv,
        try_variant_get(JSONFIELD, '$["PostalCode"]', 'STRING') AS PostalCode,
        try_variant_get(JSONFIELD, '$["ISRegion"]', 'STRING') AS ISRegion,
        try_variant_get(JSONFIELD, '$["LastUpdated"]', 'STRING') AS LastUpdated,
        try_variant_get(JSONFIELD, '$["LastUpdatedBy"]', 'STRING') AS LastUpdatedBy,
        try_variant_get(JSONFIELD, '$["AddressCode"]', 'STRING') AS AddressCode
    FROM {{ source("TEACOMMON", "LOCATIONS") }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TEACOMMON", "LOCATIONS") }})
            )
,transform_data as
(
    SELECT 
        _Filedate,
        _Filename,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        CompanyID,
        LocationCode,
        Description,
        Address1,
        Address2,
        City,
        StateProv,
        PostalCode,
        ISRegion,
        LastUpdated,
        LastUpdatedBy,
        AddressCode		
    FROM source_data
          )
,type_data as
(
    SELECT 
        CAST(_Filedate AS TIMESTAMP_NTZ) AS _FILEDATE,
        CAST(_Filename AS VARCHAR(16777216)) AS _FILENAME,
        CAST(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        CAST(_ROW_HASH as varchar(128)) as _ROW_HASH,
        CAST(CompanyID AS VARCHAR(16777216)) AS CompanyID,
        CAST(LocationCode AS VARCHAR(16777216)) AS LocationCode,
        CAST(Description AS VARCHAR(16777216)) AS Description,
        CAST(Address1 AS VARCHAR(16777216)) AS Address1,
        CAST(Address2 AS VARCHAR(16777216)) AS Address2,
        CAST(City AS VARCHAR(16777216)) AS City,
        CAST(StateProv AS VARCHAR(16777216)) AS StateProv,
        CAST(PostalCode AS VARCHAR(16777216)) AS PostalCode,
        CAST(ISRegion AS VARCHAR(16777216)) AS ISRegion,
        CAST(LastUpdated AS VARCHAR(16777216)) AS LastUpdated,
        CAST(LastUpdatedBy AS VARCHAR(16777216)) AS LastUpdatedBy,
        CAST(AddressCode AS VARCHAR(16777216)) AS AddressCode        
    FROM transform_data
        )
select * from type_data