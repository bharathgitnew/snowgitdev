{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='POWERBI_ACTIVITY'
) }}

with source_data as
(
    SELECT
         _Filename as _Filename,
        _Filedate as _Filedate,
        try_variant_get(JSONFIELD, '$["Id"]', 'STRING') AS Id,
        try_variant_get(JSONFIELD, '$["RecordType"]', 'STRING') AS RecordType,
        try_variant_get(JSONFIELD, '$["CreationTime"]', 'STRING') AS CreationTime,
        try_variant_get(JSONFIELD, '$["Operation"]', 'STRING') AS Operation,
        try_variant_get(JSONFIELD, '$["OrganizationId"]', 'STRING') AS OrganizationId,
        try_variant_get(JSONFIELD, '$["UserType"]', 'STRING') AS UserType,
        try_variant_get(JSONFIELD, '$["UserKey"]', 'STRING') AS UserKey,
        try_variant_get(JSONFIELD, '$["Workload"]', 'STRING') AS Workload,
        try_variant_get(JSONFIELD, '$["UserId"]', 'STRING') AS UserId,
        try_variant_get(JSONFIELD, '$["ClientIP"]', 'STRING') AS ClientIP,
        try_variant_get(JSONFIELD, '$["UserAgent"]', 'STRING') AS UserAgent,
        try_variant_get(JSONFIELD, '$["Activity"]', 'STRING') AS Activity,
        try_variant_get(JSONFIELD, '$["IsSuccess"]', 'STRING') AS IsSuccess,
        try_variant_get(JSONFIELD, '$["RequestId"]', 'STRING') AS RequestId,
        try_variant_get(JSONFIELD, '$["ActivityId"]', 'STRING') AS ActivityId,
        try_variant_get(JSONFIELD, '$["ItemName"]', 'STRING') AS ItemName,
        try_variant_get(JSONFIELD, '$["WorkSpaceName"]', 'STRING') AS WorkSpaceName,
        try_variant_get(JSONFIELD, '$["DatasetName"]', 'STRING') AS DatasetName,
        try_variant_get(JSONFIELD, '$["ReportName"]', 'STRING') AS ReportName,
        try_variant_get(JSONFIELD, '$["WorkspaceId"]', 'STRING') AS WorkspaceId,
        try_variant_get(JSONFIELD, '$["ObjectId"]', 'STRING') AS ObjectId,
        try_variant_get(JSONFIELD, '$["DatasetId"]', 'STRING') AS DatasetId,
        try_variant_get(JSONFIELD, '$["ReportId"]', 'STRING') AS ReportId,
        try_variant_get(JSONFIELD, '$["ReportType"]', 'STRING') AS ReportType,
        try_variant_get(JSONFIELD, '$["DistributionMethod"]', 'STRING') AS DistributionMethod,
        try_variant_get(JSONFIELD, '$["ConsumptionMethod"]', 'STRING') AS ConsumptionMethod
    FROM {{ source("POWERBI", "ACTIVITY") }} Activity
        where _Filedate > (select COALESCE(max(_Filedate),'1900-01-01') from {{ this }})
)
,transform_data as
(
    SELECT
        '{{ invocation_id }}' AS _Audit_Log_Id,
        SHA2('hash_me', 256) as _Row_Hash,
        _FILEDATE as _FILEDATE,
        _FILENAME as _FILENAME,
        Id AS ID,
        RecordType AS RECORDTYPE,
        CreationTime AS CREATIONTIME,
        Operation AS OPERATION,
        OrganizationId AS ORGANIZATIONID,
        UserType AS USERTYPE,
        UserKey AS USERKEY,
        Workload AS WORKLOAD,
        UserId AS USERID,
        ClientIP AS CLIENTIP,
        UserAgent AS USERAGENT,
        Activity AS ACTIVITY,
        IsSuccess AS ISSUCCESS,
        RequestId AS REQUESTID,
        ActivityId AS ACTIVITYID,
        ItemName AS ITEMNAME,
        WorkSpaceName AS WORKSPACENAME,
        DatasetName AS DATASETNAME,
        ReportName AS REPORTNAME,
        WorkspaceId AS WORKSPACEID,
        ObjectId AS OBJECTID,
        DatasetId AS DATASETID,
        ReportId AS REPORTID,
        ReportType AS REPORTTYPE,
        DistributionMethod AS DISTRIBUTIONMETHOD,
        ConsumptionMethod AS CONSUMPTIONMETHOD
    FROM source_data
)
, type_data AS
(
    SELECT
        CAST(_Audit_Log_Id AS VARCHAR(128))  AS _AUDIT_LOG_ID,
        CAST(_Row_Hash AS VARCHAR(128))  AS _ROW_HASH,
        CAST(_FILEDATE AS TIMESTAMP_NTZ)  AS _FILEDATE,
        CAST(_FILENAME AS VARCHAR(16777216))  AS _FILENAME,
        ID,
        RECORDTYPE,
        CAST(CREATIONTIME AS TIMESTAMP_NTZ) AS CREATIONTIME,
        OPERATION,
        ORGANIZATIONID,
        USERTYPE,
        USERKEY,
        WORKLOAD,
        USERID,
        CLIENTIP,
        USERAGENT,
        ACTIVITY,
        ISSUCCESS,
        REQUESTID,
        ACTIVITYID,
        ITEMNAME,
        WORKSPACENAME,
        DATASETNAME,
        REPORTNAME,
        WORKSPACEID,
        OBJECTID,
        DATASETID,
        REPORTID,
        REPORTTYPE,
        DISTRIBUTIONMETHOD,
        CONSUMPTIONMETHOD
    FROM transform_data
)
select * from type_data