{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='ATTACHMENTS'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
    ) }}

    with source_data as
    (
    SELECT
	ID AS ID,
	CLIENTFILE AS CLIENTFILE,
	MIMETYPE AS MIMETYPE,
	SERVERFILE AS SERVERFILE,
	FILESIZE AS FILESIZE,
	CREATEDAT AS CREATEDAT,
	CREATEDBY AS CREATEDBY,
	CREATEDBYNAME AS CREATEDBYNAME,
	_FILEDATE,
	_FILENAME
FROM {{ ref('BRONZE__TMEA_QUALITY__QVICS_C_TMEA_ATTACHMENTS') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ ref('BRONZE__TMEA_QUALITY__QVICS_C_TMEA_ATTACHMENTS') }})
    )
    ,transform_data as
    (
    SELECT
	_FILEDATE,
	_FILENAME,
	'{{ invocation_id }}' AS _AUDIT_LOG_ID,
	 SHA2('hash_me', 256) AS _ROW_HASH,
	ID,
	CLIENTFILE,
	MIMETYPE,
	SERVERFILE,
	FILESIZE,
	CREATEDAT,
	CREATEDBY,
	CREATEDBYNAME
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
	ID,
	CLIENTFILE,
	MIMETYPE,
	SERVERFILE,
	FILESIZE,
	CREATEDAT,
	CREATEDBY,
	CREATEDBYNAME
 from transform_data 
)
SELECT * from type_data