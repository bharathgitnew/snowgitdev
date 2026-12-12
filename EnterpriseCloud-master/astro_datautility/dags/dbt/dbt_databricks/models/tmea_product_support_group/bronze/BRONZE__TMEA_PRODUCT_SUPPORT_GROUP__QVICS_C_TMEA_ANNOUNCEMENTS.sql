{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_ANNOUNCEMENTS'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["announcement_J"]', 'STRING') AS announcement_J,
	try_variant_get(JSONFIELD, '$["announcement_E"]', 'STRING') AS announcement_E,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["announcedAt"]', 'STRING'),'/Date()/')) AS announcedAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["validUntil"]', 'STRING'),'/Date()/')) AS validUntil,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["createdAt"]', 'STRING'),'/Date()/')) AS createdAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["updatedAt"]', 'STRING'),'/Date()/')) AS updatedAt,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["deletedAt"]', 'STRING'),'/Date()/')) AS deletedAt,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'Announcements') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'Announcements') }})
    )
    ,transform_data as
    (
    SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	_FILEDATE
,	_FILENAME
,	ID
,	announcement_J
,	announcement_E
,	announcedAt
,	validUntil
,	createdAt
,	updatedAt
,	deletedAt
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	ID
,	announcement_J
,	announcement_E
,	announcedAt
,	validUntil
,	createdAt
,	updatedAt
,	deletedAt
 from transform_data 
)
SELECT * from type_data