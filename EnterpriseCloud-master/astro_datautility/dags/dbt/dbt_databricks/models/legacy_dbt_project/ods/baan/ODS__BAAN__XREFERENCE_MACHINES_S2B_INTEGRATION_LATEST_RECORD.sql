{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    alias='XREFERENCE_MACHINES_S2B_INTEGRATION_LATEST_RECORD',
    unique_key = ['']
) }}

with source_data as
(
SELECT
_FILEDATE,
_FILENAME,
try_variant_get(JSONFIELD, '$["Latest Trans Dt"]', 'STRING') AS `Latest Trans Dt`,
try_variant_get(JSONFIELD, '$["Trans ID"]', 'STRING') AS `Trans ID`,
try_variant_get(JSONFIELD, '$["BU"]', 'STRING') AS `BU`,
try_variant_get(JSONFIELD, '$["SN"]', 'STRING') AS `SN`,
try_variant_get(JSONFIELD, '$["SWLH Model"]', 'STRING') AS `SWLH Model`,
try_variant_get(JSONFIELD, '$["MPI Model Name"]', 'STRING') AS `MPI Model Name`,
try_variant_get(JSONFIELD, '$["TEL Model Code"]', 'STRING') AS `TEL Model Code`,
try_variant_get(JSONFIELD, '$["TEL Model Name"]', 'STRING') AS `TEL Model Name`,
try_variant_get(JSONFIELD, '$["Supplier Code"]', 'STRING') AS `Supplier Code`,
try_variant_get(JSONFIELD, '$["Revenue Method Code"]', 'STRING') AS `Revenue Method Code`,
try_variant_get(JSONFIELD, '$["Revenue Method Desc"]', 'STRING') AS `Revenue Method Desc`,
try_variant_get(JSONFIELD, '$["Cluster Flag"]', 'STRING') AS `Cluster Flag`,
try_variant_get(JSONFIELD, '$["Machine Module Type"]', 'STRING') AS `Machine Module Type`,
try_variant_get(JSONFIELD, '$["Parent SN"]', 'STRING') AS `Parent SN`,
try_variant_get(JSONFIELD, '$["Chamber Install Position"]', 'STRING') AS `Chamber Install Position`,
try_variant_get(JSONFIELD, '$["Customer Tool ID"]', 'STRING') AS `Customer Tool ID`,
try_variant_get(JSONFIELD, '$["Wafer Size"]', 'STRING') AS `Wafer Size`,
try_variant_get(JSONFIELD, '$["Table Refresh Date"]', 'STRING') AS `Table Refresh Date`,
try_variant_get(JSONFIELD, '$["Acceptance Comment"]', 'STRING') AS `Acceptance Comment`,
try_variant_get(JSONFIELD, '$["TEL Sales Order"]', 'STRING') AS `TEL Sales Order`,
try_variant_get(JSONFIELD, '$["Wisdom System Name"]', 'STRING') AS `Wisdom System Name`,
try_variant_get(JSONFIELD, '$["First Integration"]', 'STRING') AS `First Integration`
FROM {{ source('LEGACY93', 'XREFERENCE_MACHINES_S2B_INTEGRATION_LATEST_RECORD') }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('LEGACY93', 'XREFERENCE_MACHINES_S2B_INTEGRATION_LATEST_RECORD') }})
)

,transform_data as
(
SELECT
_FILEDATE,
_FILENAME,
'{{ invocation_id }}' AS _AUDIT_LOG_ID,
 SHA2('hash_me') AS _ROW_HASH,
`Latest Trans Dt`,
`Trans ID`,
`BU`,
`SN`,
`SWLH Model`,
`MPI Model Name`,
`TEL Model Code`,
`TEL Model Name`,
`Supplier Code`,
`Revenue Method Code`,
`Revenue Method Desc`,
`Cluster Flag`,
`Machine Module Type`,
`Parent SN`,
`Chamber Install Position`,
`Customer Tool ID`,
`Wafer Size`,
`Table Refresh Date`,
`Acceptance Comment`,
`TEL Sales Order`,
`Wisdom System Name`,
`First Integration`
FROM source_data
)

,type_data as 
(
SELECT
CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
`Latest Trans Dt`,
`Trans ID`,
`BU`,
`SN`,
`SWLH Model`,
`MPI Model Name`,
`TEL Model Code`,
`TEL Model Name`,
`Supplier Code`,
`Revenue Method Code`,
`Revenue Method Desc`,
`Cluster Flag`,
`Machine Module Type`,
`Parent SN`,
`Chamber Install Position`,
`Customer Tool ID`,
`Wafer Size`,
`Table Refresh Date`,
`Acceptance Comment`,
`TEL Sales Order`,
`Wisdom System Name`,
`First Integration`
from transform_data 
)
SELECT * FROM type_data