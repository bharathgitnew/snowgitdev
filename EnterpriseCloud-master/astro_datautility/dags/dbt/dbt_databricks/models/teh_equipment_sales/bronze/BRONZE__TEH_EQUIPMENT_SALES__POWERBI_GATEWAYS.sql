{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='POWERBI_GATEWAYS'
) }}

with source_data as
(
    SELECT
         _Filename as _Filename,
        _Filedate as _Filedate,
        try_variant_get(JSONFIELD, '$["@odata.context"]', 'STRING') as Context,
        r.value:`gatewayAnnotation`::variant as gatewayAnnotation,
        r.value:`gatewayId`::string as gatewayId,
        r.value:`id`::string as id,
        r.value:`name`::string as name,
        r.value:`publicKey`.`exponent`::string as exponent,
        r.value:`publicKey`.`modulus`::string as modulus,
        r.value:`type`::string as type
    FROM {{ source("POWERBI", "GATEWAYS") }} Dt,
        lateral flatten ( input => dt.try_variant_get(JSONFIELD, '$["value"]', 'STRING'), outer => true) r
)
,transform_data as
(
    SELECT
        '{{ invocation_id }}' AS _Audit_Log_Id,
        SHA2('hash_me', 256) as _Row_Hash,
        _FILEDATE as _FILEDATE,
        _FILENAME as _FILENAME,
        Context,
        gatewayAnnotation as GATEWAY_ANNOTATION,
        gatewayId AS GATEWAY_ID,
        id AS ID,
        name AS NAME,
        exponent AS EXPONENT,
        modulus AS MODULUS,
        type as TYPE
    FROM source_data
)
, type_data AS
(
    SELECT
        CAST(_Audit_Log_Id AS VARCHAR(128))  AS _AUDIT_LOG_ID,
        CAST(_Row_Hash AS VARCHAR(128))  AS _ROW_HASH,
        CAST(_FILEDATE AS TIMESTAMP_NTZ)  AS _FILEDATE,
        CAST(_FILENAME AS VARCHAR(16777216))  AS _FILENAME,
        Context,
        GATEWAY_ANNOTATION,
        GATEWAY_ID,
        ID,
        NAME,
        EXPONENT,
        MODULUS,
        TYPE
    FROM transform_data
)
select * from type_data