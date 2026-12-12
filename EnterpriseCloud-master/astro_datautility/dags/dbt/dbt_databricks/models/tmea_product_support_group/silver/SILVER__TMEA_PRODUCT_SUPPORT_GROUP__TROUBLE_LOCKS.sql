{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='TROUBLE_LOCKS'
        ,unique_key = ['']
		,tags=["qvics"]
        ,transient=false
    ) }}

    with source_data as
    (
    SELECT
	ID AS ID,
	TROUBLEID AS TROUBLEID,
	LOCKEDBY AS LOCKEDBY,
	LOCKEDBYNAME AS LOCKEDBYNAME,
	LOCKEDAT AS LOCKEDAT,
	_FILEDATE,
	_FILENAME
FROM {{ ref('BRONZE__TMEA_PRODUCT_SUPPORT_GROUP__QVICS_C_TMEA_TROUBLE_LOCKS') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ ref('BRONZE__TMEA_PRODUCT_SUPPORT_GROUP__QVICS_C_TMEA_TROUBLE_LOCKS') }})
    )
    ,transform_data as
    (
    SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID,
	 SHA2('hash_me', 256) AS _ROW_HASH,
	_FILEDATE,
	_FILENAME,
	ID,
	TROUBLEID,
	LOCKEDBY,
	LOCKEDBYNAME,
	LOCKEDAT
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
	ID,
	TROUBLEID,
	LOCKEDBY,
	LOCKEDBYNAME,
	LOCKEDAT
 from transform_data 
)
SELECT * from type_data