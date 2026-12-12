{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='TELQS_OSUSR_69G_FLEX_TYPEOFWORK'
) }}

with source_data as
(
SELECT
try_variant_get(JSONFIELD, '$["ID"]', 'STRING') AS ID,
try_variant_get(JSONFIELD, '$["FLEXID"]', 'STRING') AS FLEXID,
try_variant_get(JSONFIELD, '$["TYPEOFWORKID"]', 'STRING') AS TYPEOFWORKID

FROM {{ source('LZ_TELQS', 'OSUSR_69G_FLEX_TYPEOFWORK') }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('LZ_TELQS', 'OSUSR_69G_FLEX_TYPEOFWORK') }})
)

,transform_data as
(
SELECT
'{{ invocation_id }}' AS _AUDIT_LOG_ID,
 SHA2('hash_me', 256) AS _ROW_HASH,
ID,
FLEXID,
TYPEOFWORKID
FROM source_data
)

,type_data as 
(
SELECT
_AUDIT_LOG_ID,
_ROW_HASH,
ID,
FLEXID,
TYPEOFWORKID
from transform_data 
)
SELECT * from type_data