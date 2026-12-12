/************
    Model file generated from TelTool SQL SERVER Ingestion Utility 
    *************/
    

    {{ config(
            materialized='tel_incremental',
            incremental_strategy='insert_overwrite',
            alias='SUPPLIER_SUPPL_ACTION_DESCR',
            unique_key=[],
            transient=false    
) }} 
    
    with source_data as (
        SELECT
        try_variant_get(JSONFIELD, '$["ACTION_ID"]', 'DECIMAL(38,9)') AS ACTION_ID, 
 	 	try_variant_get(JSONFIELD, '$["DESCR"]', 'STRING') AS DESCR,
        _FILEDATE,
		_FILENAME
        FROM {{ source('SUPPLIER', 'SUPPL_ACTION_DESCR') }} AS SUPPL_ACTION_DESCR
        WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('SUPPLIER', 'SUPPL_ACTION_DESCR') }})
    ),
    transform_data as (
        SELECT
    	'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        _FILEDATE,
		_FILENAME,
        ACTION_ID, 
 	 	DESCR
        FROM source_data
    ),
    type_data as (
        SELECT
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(ACTION_ID AS NUMBER(38,0)) AS ACTION_ID, 
 	 	CAST(DESCR AS VARCHAR(16777216)) AS DESCR
        FROM transform_data
    )
    SELECT * FROM type_data