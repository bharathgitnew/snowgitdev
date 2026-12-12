/************
    Model file generated from TelTool SQL SERVER Ingestion Utility 
    *************/
    
    {{ config(
            materialized='tel_incremental',
            incremental_strategy='insert_overwrite',
            alias='SUPPLIER_SUPPL_CHG_REQUEST_PART_INFO',
            unique_key=[],
            transient=false    
) }} 
    
    with source_data as (
        SELECT
        try_variant_get(JSONFIELD, '$["REQUEST_ID"]', 'DECIMAL(38,9)') AS REQUEST_ID, 
 	 	try_variant_get(JSONFIELD, '$["LINE_NBR"]', 'DECIMAL(38,9)') AS LINE_NBR, 
 	 	try_variant_get(JSONFIELD, '$["TEL_PART_NBR"]', 'STRING') AS TEL_PART_NBR, 
 	 	try_variant_get(JSONFIELD, '$["MODEL_NAME"]', 'STRING') AS MODEL_NAME, 
 	 	try_variant_get(JSONFIELD, '$["MANUFACTURER"]', 'STRING') AS MANUFACTURER, 
 	 	try_variant_get(JSONFIELD, '$["PRICE"]', 'DECIMAL(38,9)') AS PRICE, 
 	 	try_variant_get(JSONFIELD, '$["LEAD_TIME"]', 'DECIMAL(38,9)') AS LEAD_TIME, 
 	 	try_variant_get(JSONFIELD, '$["IS_EVALUATION_DATA_PROVIDED"]', 'DECIMAL(38,9)') AS IS_EVALUATION_DATA_PROVIDED, 
 	 	try_variant_get(JSONFIELD, '$["APPLICABLE_DEPARTMENTS"]', 'STRING') AS APPLICABLE_DEPARTMENTS, 
 	 	try_variant_get(JSONFIELD, '$["CHANGE_APPROVAL"]', 'STRING') AS CHANGE_APPROVAL, 
 	 	try_variant_get(JSONFIELD, '$["ALTERNATIVE_PARTS"]', 'STRING') AS ALTERNATIVE_PARTS, 
 	 	try_variant_get(JSONFIELD, '$["REMARKS"]', 'STRING') AS REMARKS, 
 	 	try_variant_get(JSONFIELD, '$["ROHS_COMPLIANCE"]', 'STRING') AS ROHS_COMPLIANCE, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["LAST_ORDER_TIMING"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS LAST_ORDER_TIMING, 
 	 	try_variant_get(JSONFIELD, '$["QTY"]', 'DECIMAL(38,9)') AS QTY, 
 	 	try_variant_get(JSONFIELD, '$["EST_STOCK_AVAILABLE"]', 'DECIMAL(38,9)') AS EST_STOCK_AVAILABLE,
        _FILEDATE,
		_FILENAME
        FROM {{ source('SUPPLIER', 'SUPPL_CHG_REQUEST_PART_INFO') }} AS SUPPL_CHG_REQUEST_PART_INFO
        WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('SUPPLIER', 'SUPPL_CHG_REQUEST_PART_INFO') }})
    ),
    transform_data as (
        SELECT
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        _FILEDATE,
		_FILENAME,		
        REQUEST_ID, 
 	 	LINE_NBR, 
 	 	TEL_PART_NBR, 
 	 	MODEL_NAME, 
 	 	MANUFACTURER, 
 	 	PRICE, 
 	 	LEAD_TIME, 
 	 	IS_EVALUATION_DATA_PROVIDED, 
 	 	APPLICABLE_DEPARTMENTS, 
 	 	CHANGE_APPROVAL, 
 	 	ALTERNATIVE_PARTS, 
 	 	REMARKS, 
 	 	ROHS_COMPLIANCE, 
 	 	LAST_ORDER_TIMING, 
 	 	QTY, 
 	 	EST_STOCK_AVAILABLE
        FROM source_data
    ),
    type_data as (
        SELECT
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(REQUEST_ID AS NUMBER(38,0)) AS REQUEST_ID, 
 	 	CAST(LINE_NBR AS NUMBER(38,0)) AS LINE_NBR, 
 	 	TEL_PART_NBR, 
 	 	MODEL_NAME, 
 	 	MANUFACTURER, 
 	 	CAST(PRICE AS NUMBER(38,0)) AS PRICE, 
 	 	CAST(LEAD_TIME AS NUMBER(38,0)) AS LEAD_TIME, 
 	 	CAST(IS_EVALUATION_DATA_PROVIDED AS NUMBER(38,0)) AS IS_EVALUATION_DATA_PROVIDED, 
 	 	APPLICABLE_DEPARTMENTS, 
 	 	CHANGE_APPROVAL, 
 	 	ALTERNATIVE_PARTS, 
 	 	REMARKS, 
 	 	ROHS_COMPLIANCE, 
 	 	CAST(LAST_ORDER_TIMING AS TIMESTAMP_NTZ) AS LAST_ORDER_TIMING, 
 	 	CAST(QTY AS NUMBER(38,0)) AS QTY, 
 	 	CAST(EST_STOCK_AVAILABLE AS NUMBER(38,0)) AS EST_STOCK_AVAILABLE
        FROM transform_data
    )
    SELECT * FROM type_data