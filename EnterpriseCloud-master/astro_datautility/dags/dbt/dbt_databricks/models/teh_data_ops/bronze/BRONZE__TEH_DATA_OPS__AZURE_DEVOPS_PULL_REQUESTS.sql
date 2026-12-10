{{ config(
    alias='AZURE_DEVOPS_PULL_REQUESTS',
    materialized='tel_incremental',
    incremental_strategy='merge',
    unique_key = ['PULLREQUESTID'],
) }}


with source_data as (
    SELECT
        _FILENAME as _FILENAME,
        _FILEDATE as _FILEDATE,
        try_variant_get(JSONFIELD, '$["repository"]', 'STRING') as REPOSITORY,
        try_variant_get(JSONFIELD, '$["pullRequestId"]', 'STRING') as PULLREQUESTID,
        try_variant_get(JSONFIELD, '$["codeReviewId"]', 'STRING') as CODEREVIEWID,
        try_variant_get(JSONFIELD, '$["status"]', 'STRING') as STATUS,
        try_variant_get(JSONFIELD, '$["createdBy"]', 'STRING') as CREATEDBY,
        try_variant_get(JSONFIELD, '$["creationDate"]', 'STRING') as CREATIONDATE,
        try_variant_get(JSONFIELD, '$["closedDate"]', 'STRING') as CLOSEDDATE,
        try_variant_get(JSONFIELD, '$["title"]', 'STRING') as TITLE,
        try_variant_get(JSONFIELD, '$["description"]', 'STRING') as DESCRIPTION,
        try_variant_get(JSONFIELD, '$["sourceRefName"]', 'STRING') as SOURCEREFNAME,
        try_variant_get(JSONFIELD, '$["targetRefName"]', 'STRING') as TARGETREFNAME,
        try_variant_get(JSONFIELD, '$["mergeStatus"]', 'STRING') as MERGESTATUS,
        try_variant_get(JSONFIELD, '$["isDraft"]', 'STRING') as ISDRAFT,
        try_variant_get(JSONFIELD, '$["mergeId"]', 'STRING') as MERGEID,
        try_variant_get(JSONFIELD, '$["lastMergeSourceCommit"]', 'STRING') as LASTMERGESOURCECOMMIT,
        try_variant_get(JSONFIELD, '$["lastMergeTargetCommit"]', 'STRING') as LASTMERGETARGETCOMMIT,
        try_variant_get(JSONFIELD, '$["lastMergeCommit"]', 'STRING') as LASTMERGECOMMIT,
        try_variant_get(JSONFIELD, '$["reviewers"]', 'STRING') as REVIEWERS,
        try_variant_get(JSONFIELD, '$["url"]', 'STRING') as URL,
        try_variant_get(JSONFIELD, '$["_links"]', 'STRING') as _LINKS,
        try_variant_get(JSONFIELD, '$["completionOptions"]', 'STRING') as COMPLETIONOPTIONS,
        try_variant_get(JSONFIELD, '$["supportsIterations"]', 'STRING') as SUPPORTSITERATIONS,
        try_variant_get(JSONFIELD, '$["completionQueueTime"]', 'STRING') as COMPLETIONQUEUETIME,
        try_variant_get(JSONFIELD, '$["closedBy"]', 'STRING') as CLOSEDBY,
        try_variant_get(JSONFIELD, '$["artifactId"]', 'STRING') as ARTIFACTID,
    FROM {{ source("AZURE_DEVOPS", "PULL_REQUESTS") }}
    WHERE _Filedate>(SELECT COALESCE(MAX(_Filedate),'1900-01-01') from {{this}})
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY PULLREQUESTID ORDER BY _FILEDATE DESC )) = 1  
),

transform_data as (
    select
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        sha2('hash_me') as _ROW_HASH,
        *,
    from source_data
),

type_data as (
    select
        _AUDIT_LOG_ID,
        _ROW_HASH,
        _FILENAME,
        _FILEDATE,
        REPOSITORY::object as REPOSITORY,
        PULLREQUESTID::int as PULLREQUESTID,
        CODEREVIEWID::int as CODEREVIEWID,
        STATUS::string as STATUS,
        CREATEDBY::object as CREATEDBY,
        CREATIONDATE::string as CREATIONDATE,
        CLOSEDDATE::string as CLOSEDDATE,
        TITLE::string as TITLE,
        DESCRIPTION::string as DESCRIPTION,
        SOURCEREFNAME::string as SOURCEREFNAME,
        TARGETREFNAME::string as TARGETREFNAME,
        MERGESTATUS::string as MERGESTATUS,
        ISDRAFT::boolean as ISDRAFT,
        MERGEID::string as MERGEID,
        LASTMERGESOURCECOMMIT::object as LASTMERGESOURCECOMMIT,
        LASTMERGETARGETCOMMIT::object as LASTMERGETARGETCOMMIT,
        LASTMERGECOMMIT::object as LASTMERGECOMMIT,
        REVIEWERS::array as REVIEWERS,
        URL::string as URL,
        _LINKS::object as _LINKS,
        COMPLETIONOPTIONS::object as COMPLETIONOPTIONS,
        SUPPORTSITERATIONS::boolean as SUPPORTSITERATIONS,
        COMPLETIONQUEUETIME::string as COMPLETIONQUEUETIME,
        CLOSEDBY::object as CLOSEDBY,
        ARTIFACTID::string as ARTIFACTID,
    from transform_data
)

select * from type_data