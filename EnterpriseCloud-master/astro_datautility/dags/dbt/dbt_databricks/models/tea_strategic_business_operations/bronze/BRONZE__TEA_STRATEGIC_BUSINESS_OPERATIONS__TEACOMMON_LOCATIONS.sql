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
        _Filename,
        _Filedate,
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
        AddressCode,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH 
    FROM source_data
          )
,type_data as
(
    SELECT 
        CAST(_Filedate AS TIMESTAMP_NTZ) AS _FILEDATE,
        _Filename AS _FILENAME,
        _AUDIT_LOG_ID as _AUDIT_LOG_ID,
        _ROW_HASH as _ROW_HASH,
        CompanyID AS CompanyID,
        LocationCode AS LocationCode,
        Description AS Description,
        Address1 AS Address1,
        Address2 AS Address2,
        City AS City,
        StateProv AS StateProv,
        PostalCode AS PostalCode,
        ISRegion AS ISRegion,
        LastUpdated AS LastUpdated,
        LastUpdatedBy AS LastUpdatedBy,
        AddressCode AS AddressCode
    FROM transform_data
        )
select * from type_data