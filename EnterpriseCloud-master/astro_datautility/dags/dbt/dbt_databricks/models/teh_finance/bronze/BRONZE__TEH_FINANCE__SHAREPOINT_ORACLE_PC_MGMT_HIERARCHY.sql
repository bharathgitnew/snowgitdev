{{ config(
materialized='tel_incremental'
,incremental_strategy='insert_overwrite'
,alias='SHAREPOINT_ORACLE_PC_MGMT_HIERARCHY'
,transient=false
) }}


with source_data AS 
(
    SELECT
    _FILENAME,
    _FILEDATE,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Title::STRING as PROFIT_CENTER,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').COST_CENTER::STRING as COST_CENTER,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').SVP_LEVEL::STRING as SVP_LEVEL,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').DIRECTOR_VP_LEVEL::STRING as DIRECTOR_VP_LEVEL,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').MANAGER_LEVEL::STRING as MANAGER_LEVEL,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').BUDGET_PLANNER::STRING as BUDGET_PLANNER,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Created::STRING as CREATED,
    try_variant_get(JSONFIELD, '$["fields"]', 'STRING').Modified::STRING as MODIFIED,
    DataItems.value:email::STRING AS CREATEDBY,
    DataItems1.value:email::STRING AS MODIFIEDBY  
    FROM {{source('SHAREPOINT', 'ORACLE_PC_MGMT_HIERARCHY')}},
    LATERAL FLATTEN (input => try_variant_get(JSONFIELD, '$["createdBy"]', 'STRING')) DataItems,
    LATERAL FLATTEN (input => try_variant_get(JSONFIELD, '$["lastModifiedBy"]', 'STRING')) DataItems1 
    WHERE _FILEDATE = (SELECT MAX(_FILEDATE) from {{ source('SHAREPOINT','ORACLE_PC_MGMT_HIERARCHY') }})
)

,transform_data AS
(
    SELECT 
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        PROFIT_CENTER,
        COST_CENTER,
        LPAD(SVP_LEVEL,6,0) AS SVP_LEVEL,
        LPAD(DIRECTOR_VP_LEVEL,6,0) AS DIRECTOR_VP_LEVEL,
        LPAD(MANAGER_LEVEL,6,0) AS MANAGER_LEVEL,
        LPAD(BUDGET_PLANNER,6,0) AS BUDGET_PLANNER,
        CREATED,
        MODIFIED,
        CREATEDBY,
        MODIFIEDBY
    FROM source_data
)

,type_data AS 
(
    SELECT 
        _FILENAME,
        _FILEDATE,
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        PROFIT_CENTER,
        COST_CENTER,
        SVP_LEVEL,
        DIRECTOR_VP_LEVEL,
        MANAGER_LEVEL,
        BUDGET_PLANNER,
        CREATED,
        MODIFIED,
        CREATEDBY,
        MODIFIEDBY
    FROM transform_data
)

SELECT * FROM type_data

