{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    alias='TPS',
    transient=false
) }}

with source_data as (
SELECT
    _FILEDATE,
    _FILENAME,
    try_variant_get(JSONFIELD, '$["RTISS_No"]', 'STRING') AS RTISS_NO,
    try_variant_get(JSONFIELD, '$["BU"]', 'STRING') AS BU,
    try_variant_get(JSONFIELD, '$["Subject"]', 'STRING') AS SUBJECT,
    try_variant_get(JSONFIELD, '$["Author"]', 'STRING') AS AUTHOR,
    try_variant_get(JSONFIELD, '$["CustomerName"]', 'STRING') AS CUSTOMERNAME,
    try_variant_get(JSONFIELD, '$["ModelName"]', 'STRING') AS MODELNAME,
    try_variant_get(JSONFIELD, '$["ModuleName"]', 'STRING') AS MODULENAME,
    try_variant_get(JSONFIELD, '$["Details"]', 'STRING') AS DETAILS,
    try_variant_get(JSONFIELD, '$["Mac_sn"]', 'STRING') AS MAC_SN,
    try_variant_get(JSONFIELD, '$["NCDRNo"]', 'STRING') AS NCDRNO,
    try_variant_get(JSONFIELD, '$["Status"]', 'STRING') AS STATUS,
    REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["OccurrenceDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS OCCURRENCEDATE,
    try_variant_get(JSONFIELD, '$["DeptInCharge"]', 'STRING') AS DEPTINCHARGE,
    try_variant_get(JSONFIELD, '$["PersonInCharge"]', 'STRING') AS PERSONINCHARGE,
    REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["CompletionDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS COMPLETIONDATE,
    REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DueDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS DUEDATE,
    try_variant_get(JSONFIELD, '$["MachineWarrantyStatus"]', 'STRING') AS MACHINEWARRANTYSTATUS,
    REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["LastUpdatedAt"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS LASTUPDATEDAT,
    try_variant_get(JSONFIELD, '$["URL"]', 'STRING') AS URL
FROM {{ source('RTISS', 'TPS') }} AS CT
WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('RTISS', 'TPS') }})
),
transform_data as (
SELECT
    _FILEDATE,
    _FILENAME,
    '{{ invocation_id }}' AS _AUDIT_LOG_ID,
    SHA2('hash_me') as _ROW_HASH,
    RTISS_NO,
    BU,
    SUBJECT,
    AUTHOR,
    CUSTOMERNAME,
    MODELNAME,
    MODULENAME,
    DETAILS,
    MAC_SN,
    NCDRNO,
    STATUS,
    OCCURRENCEDATE,
    DEPTINCHARGE,
    PERSONINCHARGE,
    COMPLETIONDATE,
    DUEDATE,
    MACHINEWARRANTYSTATUS,
    LASTUPDATEDAT,
    URL
FROM source_data
),
type_data as (
SELECT
    CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
    CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
    CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
    CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
    CAST(RTISS_NO AS NUMBER(38,0)) AS RTISS_NO,
    BU,
    SUBJECT,
    AUTHOR,
    CUSTOMERNAME,
    MODELNAME,
    MODULENAME,
    DETAILS,
    MAC_SN,
    NCDRNO,
    STATUS,
    CAST(OCCURRENCEDATE AS TIMESTAMP_NTZ) AS OCCURRENCEDATE,
    DEPTINCHARGE,
    PERSONINCHARGE,
    CAST(COMPLETIONDATE AS TIMESTAMP_NTZ) AS COMPLETIONDATE,
    CAST(DUEDATE AS TIMESTAMP_NTZ) AS DUEDATE,
    MACHINEWARRANTYSTATUS,
    CAST(LASTUPDATEDAT AS TIMESTAMP_NTZ) AS LASTUPDATEDAT,
    URL
FROM transform_data
)
SELECT * FROM type_data