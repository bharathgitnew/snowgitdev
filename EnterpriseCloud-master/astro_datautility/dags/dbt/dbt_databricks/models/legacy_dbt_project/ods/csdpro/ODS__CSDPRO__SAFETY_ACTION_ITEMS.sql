/************
    Model file generated from TelTool SQL SERVER Ingestion Utility 
    *************/
    

    {{ config(
            materialized='incremental',
            incremental_strategy='insert_overwrite',
            alias='SAFETY_ACTION_ITEMS',
            unique_key=[],
            transient=false    
) }} 
    
    with source_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
        try_variant_get(JSONFIELD, '$["ACTION_ITEM_ID "]', 'DECIMAL(38,9)') AS ACTION_ITEM_ID , 
 	 	try_variant_get(JSONFIELD, '$["INCIDENT_INVESTIGATION_ID"]', 'DECIMAL(38,9)') AS INCIDENT_INVESTIGATION_ID, 
 	 	try_variant_get(JSONFIELD, '$["INCIDENT_TITLE"]', 'STRING') AS INCIDENT_TITLE, 
 	 	try_variant_get(JSONFIELD, '$["FIRST_NAME"]', 'STRING') AS FIRST_NAME, 
 	 	try_variant_get(JSONFIELD, '$["LAST_NAME"]', 'STRING') AS LAST_NAME, 
 	 	try_variant_get(JSONFIELD, '$["DESCRIPTION"]', 'STRING') AS DESCRIPTION, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["DUE_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS DUE_DATE, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["COMPLETED_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS COMPLETED_DATE, 
 	 	try_variant_get(JSONFIELD, '$["STATUS"]', 'STRING') AS STATUS, 
 	 	try_variant_get(JSONFIELD, '$["UPDATER_ID"]', 'DECIMAL(38,9)') AS UPDATER_ID, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["UPDATED_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS UPDATED_DATE, 
 	 	try_variant_get(JSONFIELD, '$["COMMENT"]', 'STRING') AS COMMENT, 
 	 	try_variant_get(JSONFIELD, '$["COMMENT_FIRST_NAME"]', 'STRING') AS COMMENT_FIRST_NAME, 
 	 	try_variant_get(JSONFIELD, '$["COMMENT_LAST_NAME"]', 'STRING') AS COMMENT_LAST_NAME, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["COMMENT_CREATED_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS COMMENT_CREATED_DATE, 
 	 	try_variant_get(JSONFIELD, '$["INCIDENT_ID"]', 'DECIMAL(38,9)') AS INCIDENT_ID
        FROM {{ source('CSDPRO', 'SAFETY_ACTION_ITEMS') }} AS SAFETY_ACTION_ITEMS
        WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('CSDPRO', 'SAFETY_ACTION_ITEMS') }})
    ),
    transform_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
        ACTION_ITEM_ID , 
 	 	INCIDENT_INVESTIGATION_ID, 
 	 	INCIDENT_TITLE, 
 	 	FIRST_NAME, 
 	 	LAST_NAME, 
 	 	DESCRIPTION, 
 	 	DUE_DATE, 
 	 	COMPLETED_DATE, 
 	 	STATUS, 
 	 	UPDATER_ID, 
 	 	UPDATED_DATE, 
 	 	COMMENT, 
 	 	COMMENT_FIRST_NAME, 
 	 	COMMENT_LAST_NAME, 
 	 	COMMENT_CREATED_DATE, 
 	 	INCIDENT_ID
        FROM source_data
    ),
    type_data as (
        SELECT
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        CAST(ACTION_ITEM_ID  AS NUMBER(38,0)) AS ACTION_ITEM_ID , 
 	 	CAST(INCIDENT_INVESTIGATION_ID AS NUMBER(38,0)) AS INCIDENT_INVESTIGATION_ID, 
 	 	INCIDENT_TITLE, 
 	 	FIRST_NAME, 
 	 	LAST_NAME, 
 	 	DESCRIPTION, 
 	 	CAST(DUE_DATE AS TIMESTAMP_NTZ) AS DUE_DATE, 
 	 	CAST(COMPLETED_DATE AS TIMESTAMP_NTZ) AS COMPLETED_DATE, 
 	 	STATUS, 
 	 	CAST(UPDATER_ID AS NUMBER(38,0)) AS UPDATER_ID, 
 	 	CAST(UPDATED_DATE AS TIMESTAMP_NTZ) AS UPDATED_DATE, 
 	 	COMMENT, 
 	 	COMMENT_FIRST_NAME, 
 	 	COMMENT_LAST_NAME, 
 	 	CAST(COMMENT_CREATED_DATE AS TIMESTAMP_NTZ) AS COMMENT_CREATED_DATE, 
 	 	CAST(INCIDENT_ID AS NUMBER(38,0)) AS INCIDENT_ID
        FROM transform_data
    )
    SELECT * FROM type_data