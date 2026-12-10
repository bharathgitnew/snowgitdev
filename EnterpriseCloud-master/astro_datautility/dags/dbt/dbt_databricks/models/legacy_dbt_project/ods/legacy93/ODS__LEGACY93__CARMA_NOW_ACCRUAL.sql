/************
    Model file generated from TelTool SQL SERVER Ingestion Utility 
    *************/
    

    {{ config(
            materialized='incremental',
            incremental_strategy='insert_overwrite',
            alias='CARMA_NOW_ACCRUAL',
            unique_key=[],
            transient=false    
) }} 
    
    with source_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
        try_variant_get(JSONFIELD, '$["SO_Num"]', 'STRING') AS SO_Num, 
 	 	try_variant_get(JSONFIELD, '$["Line_Number"]', 'STRING') AS Line_Number, 
 	 	try_variant_get(JSONFIELD, '$["Part_number"]', 'STRING') AS Part_number, 
 	 	try_variant_get(JSONFIELD, '$["Used_Qty"]', 'DECIMAL(38,9)') AS Used_Qty, 
 	 	try_variant_get(JSONFIELD, '$["Approved"]', 'STRING') AS Approved, 
 	 	try_variant_get(JSONFIELD, '$["NCDR_Number"]', 'DECIMAL(38,9)') AS NCDR_Number, 
 	 	try_variant_get(JSONFIELD, '$["Process_Status"]', 'DECIMAL(38,9)') AS Process_Status, 
 	 	try_variant_get(JSONFIELD, '$["Error_Message"]', 'STRING') AS Error_Message, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["rma_order_date"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS rma_order_date, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["Global_Approval"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS Global_Approval, 
 	 	try_variant_get(JSONFIELD, '$["Globally_Approved"]', 'STRING') AS Globally_Approved, 
 	 	try_variant_get(JSONFIELD, '$["Unit_Of_Measure"]', 'STRING') AS Unit_Of_Measure
        FROM {{ source('LEGACY93', 'CARMA_NOW_ACCRUAL') }} AS CARMA_NOW_ACCRUAL
        WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('LEGACY93', 'CARMA_NOW_ACCRUAL') }})
    ),
    transform_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
        SO_NUM, 
 	 	LINE_NUMBER, 
 	 	PART_NUMBER, 
 	 	USED_QTY, 
 	 	APPROVED, 
 	 	NCDR_NUMBER, 
 	 	PROCESS_STATUS, 
 	 	ERROR_MESSAGE, 
 	 	RMA_ORDER_DATE, 
 	 	GLOBAL_APPROVAL, 
 	 	GLOBALLY_APPROVED, 
 	 	UNIT_OF_MEASURE
        FROM source_data
    ),
    type_data as (
        SELECT
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        SO_NUM, 
 	 	LINE_NUMBER, 
 	 	PART_NUMBER, 
 	 	CAST(USED_QTY AS NUMBER(38,0)) AS USED_QTY, 
 	 	APPROVED, 
 	 	CAST(NCDR_NUMBER AS NUMBER(38,0)) AS NCDR_NUMBER, 
 	 	CAST(PROCESS_STATUS AS NUMBER(38,0)) AS PROCESS_STATUS, 
 	 	ERROR_MESSAGE, 
 	 	CAST(RMA_ORDER_DATE AS TIMESTAMP_NTZ) AS RMA_ORDER_DATE, 
 	 	CAST(GLOBAL_APPROVAL AS TIMESTAMP_NTZ) AS GLOBAL_APPROVAL, 
 	 	GLOBALLY_APPROVED, 
 	 	UNIT_OF_MEASURE
        FROM transform_data
    )
    SELECT * FROM type_data