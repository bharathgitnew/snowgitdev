{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='ACTIVEDIRECTORY_USERLIST',
    unique_key = ['UserId']
) }}


with source_data as
(
    SELECT
        _Filename as _Filename,
        _Filedate as _Filedate,
        try_variant_get(JSONFIELD, '$["id"]', 'STRING') AS UserId,
        try_variant_get(JSONFIELD, '$["userPrincipalName"]', 'STRING') AS UserPrincipalName,
        'User' AS ObjectType,
        try_variant_get(JSONFIELD, '$["usageLocation"]', 'STRING') AS UsageLocation,
        try_variant_get(JSONFIELD, '$["givenName"]', 'STRING') AS GivenName,
        try_variant_get(JSONFIELD, '$["surname"]', 'STRING') AS Surname,
        try_variant_get(JSONFIELD, '$["accountEnabled"]', 'STRING') AS AccountEnabled,
        try_variant_get(JSONFIELD, '$["mailNickname"]', 'STRING') AS MailNickname,
        try_variant_get(JSONFIELD, '$["mail"]', 'STRING') AS Mail,
        try_variant_get(JSONFIELD, '$["displayName"]', 'STRING') AS DisplayName,
        try_variant_get(JSONFIELD, '$["userType"]', 'STRING') AS UserType,
    {%- if is_tel_incremental() %}
    FROM {{ source("ACTIVEDIRECTORY", "USERLIST") }}
    WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("ACTIVEDIRECTORY", "USERLIST") }})
    {%- else %}
    FROM {{ source("ACTIVEDIRECTORY", "USERLIST") }}
    QUALIFY (ROW_NUMBER() OVER (PARTITION BY UserId ORDER BY _Filedate DESC) )= 1
    {%- endif %}
)
,transform_data as
(
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        UserId AS UserId,
        UserPrincipalName AS UserPrincipalName,
        ObjectType AS ObjectType,
        UsageLocation AS UsageLocation,
        GivenName AS GivenName,
        Surname AS SurName,
        AccountEnabled AS AccountEnabled,
        MailNickname AS MailNickname,
        Mail AS Mail,
        DisplayName AS DisplayName,
        UserType AS UserType
FROM source_data
)
,type_data AS
(
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        CAST(UserId AS VARCHAR(16777216) ) AS UserId,
        CAST(UserPrincipalName AS VARCHAR(16777216) )  AS UserPrincipalName,
        CAST(ObjectType AS VARCHAR(16777216) )  AS ObjectType,
        CAST(UsageLocation AS VARCHAR(16777216) )  AS UsageLocation,
        CAST(GivenName AS VARCHAR(16777216) )  AS GivenName,
        CAST(Surname AS VARCHAR(16777216) )  AS SurName,
        CAST(AccountEnabled AS VARCHAR(16777216) )  AS AccountEnabled,
        CAST(MailNickname AS VARCHAR(16777216) )  AS MailNickname,
        CAST(Mail AS VARCHAR(16777216) )  AS Mail,
        CAST(DisplayName AS VARCHAR(16777216) )  AS DisplayName,
        CAST(UserType AS VARCHAR(16777216) )  AS UserType
FROM transform_data
)
select * from type_data