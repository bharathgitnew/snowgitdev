/************
Model file generated from legacy93DbtTemplateUtility.ipynb
*************/


{{ config(
      materialized='tel_incremental',
      incremental_strategy='insert_overwrite',
      alias='SHAREPOINT_MAP_ORACLE_ACCOUNT',
      transient=false
) }}

with source_data as (
  SELECT
    try_variant_get(JSONFIELD, '$["ORACLE_ACCOUNT_NUMBER"]', 'STRING') AS `ORACLE_ACCOUNT_NUMBER`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_NAME"]', 'STRING') AS `ACCOUNT_NAME`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_LV1"]', 'STRING') AS `ACCOUNT_LV1`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_LV2"]', 'STRING') AS `ACCOUNT_LV2`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_LV3"]', 'STRING') AS `ACCOUNT_LV3`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_LV4"]', 'STRING') AS `ACCOUNT_LV4`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_MREP_L1"]', 'STRING') AS `ACCOUNT_MREP_L1`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_MREP_LV2"]', 'STRING') AS `ACCOUNT_MREP_LV2`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_MREP_LV3"]', 'STRING') AS `ACCOUNT_MREP_LV3`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_SLR_LV1"]', 'STRING') AS `ACCOUNT_SLR_LV1`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_SLR_LV2"]', 'STRING') AS `ACCOUNT_SLR_LV2`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_LVBS"]', 'STRING') AS `ACCOUNT_LVBS`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_MREP_LV4"]', 'STRING') AS `ACCOUNT_MREP_LV4`,
    try_variant_get(JSONFIELD, '$["ACCOUNT_MREP_LV5"]', 'STRING') AS `ACCOUNT_MREP_LV5`,
    _FILEDATE,
    _FILENAME
  FROM {{ source('SHAREPOINT','MAP_ORACLE_ACCOUNT') }}
  WHERE _FILEDATE = (
    SELECT MAX(_FILEDATE)
    FROM {{ source('SHAREPOINT','MAP_ORACLE_ACCOUNT') }}
  )
),

transform_data as (
  SELECT
    '{{ invocation_id }}' AS AUDIT_LOG_ID,
    SHA2('hash_me', 256) AS _ROW_HASH,
    _FILEDATE,
    _FILENAME,
    `ORACLE_ACCOUNT_NUMBER`,
    `ACCOUNT_NAME`,
    `ACCOUNT_LV1`,
    `ACCOUNT_LV2`,
    `ACCOUNT_LV3`,
    `ACCOUNT_LV4`,
    `ACCOUNT_MREP_L1`,
    `ACCOUNT_MREP_LV2`,
    `ACCOUNT_MREP_LV3`,
    `ACCOUNT_SLR_LV1`,
    `ACCOUNT_SLR_LV2`,
    `ACCOUNT_LVBS`,
    `ACCOUNT_MREP_LV4`,
    `ACCOUNT_MREP_LV5`  
  FROM source_data
),

type_data as (
  SELECT
    AUDIT_LOG_ID,
    _ROW_HASH,
    _FILEDATE,
    _FILENAME,
    `ORACLE_ACCOUNT_NUMBER`,
    `ACCOUNT_NAME`,
    `ACCOUNT_LV1`,
    `ACCOUNT_LV2`,
    `ACCOUNT_LV3`,
    `ACCOUNT_LV4`,
    `ACCOUNT_MREP_L1`,
    `ACCOUNT_MREP_LV2`,
    `ACCOUNT_MREP_LV3`,
    `ACCOUNT_SLR_LV1`,
    `ACCOUNT_SLR_LV2`,
    `ACCOUNT_LVBS`,
    `ACCOUNT_MREP_LV4`,
    `ACCOUNT_MREP_LV5`
  FROM transform_data
)

SELECT * FROM type_data