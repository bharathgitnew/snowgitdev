/************
    Model file generated from TelTool SQL SERVER Ingestion Utility 
    *************/
    

    {{ config(
            materialized='incremental',
            incremental_strategy='insert_overwrite',
            alias='BAANV_SERVICE_ORDERS_ACCRUAL',
            unique_key=[],
            transient=false    
) }} 
    
    with source_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
        try_variant_get(JSONFIELD, '$["SERVICE_ORDER_NO"]', 'STRING') AS SERVICE_ORDER_NO, 
 	 	try_variant_get(JSONFIELD, '$["ACTIVITY_LINE"]', 'DOUBLE') AS ACTIVITY_LINE, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["ORDER_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS ORDER_DATE, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["ORDER_DT"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS ORDER_DT, 
 	 	try_variant_get(JSONFIELD, '$["ORDER_STATUS"]', 'DOUBLE') AS ORDER_STATUS, 
 	 	try_variant_get(JSONFIELD, '$["ORDER_STATUS_DESC"]', 'STRING') AS ORDER_STATUS_DESC, 
 	 	try_variant_get(JSONFIELD, '$["ACTIVITY_STATUS"]', 'DOUBLE') AS ACTIVITY_STATUS, 
 	 	try_variant_get(JSONFIELD, '$["ACTIVITY_STATUS_DESC"]', 'STRING') AS ACTIVITY_STATUS_DESC, 
 	 	try_variant_get(JSONFIELD, '$["CUSTOMER_PO"]', 'STRING') AS CUSTOMER_PO, 
 	 	try_variant_get(JSONFIELD, '$["CUSTOMER_PO_LINE"]', 'STRING') AS CUSTOMER_PO_LINE, 
 	 	try_variant_get(JSONFIELD, '$["LINE_NUMBER"]', 'DOUBLE') AS LINE_NUMBER, 
 	 	try_variant_get(JSONFIELD, '$["DELIVERY_TYPE"]', 'STRING') AS DELIVERY_TYPE, 
 	 	try_variant_get(JSONFIELD, '$["ITEM"]', 'STRING') AS ITEM, 
 	 	try_variant_get(JSONFIELD, '$["ORDERED_QTY"]', 'DECIMAL(38,9)') AS ORDERED_QTY, 
 	 	try_variant_get(JSONFIELD, '$["DELIVERED_QTY"]', 'DOUBLE') AS DELIVERED_QTY, 
 	 	try_variant_get(JSONFIELD, '$["TO_BE_DEL_QTY"]', 'DOUBLE') AS TO_BE_DEL_QTY, 
 	 	try_variant_get(JSONFIELD, '$["TRANSACTION_TYPE"]', 'STRING') AS TRANSACTION_TYPE, 
 	 	REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["INVOICE_DATE"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP AS INVOICE_DATE, 
 	 	try_variant_get(JSONFIELD, '$["COST_LINE_STATUS"]', 'STRING') AS COST_LINE_STATUS, 
 	 	try_variant_get(JSONFIELD, '$["INVOICE_STATUS"]', 'STRING') AS INVOICE_STATUS
        FROM {{ source('LEGACY93', 'BAANV_SERVICE_ORDERS_ACCRUAL') }} AS BAANV_SERVICE_ORDERS_ACCRUAL
        WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('LEGACY93', 'BAANV_SERVICE_ORDERS_ACCRUAL') }})
    ),
    transform_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
        SERVICE_ORDER_NO, 
 	 	ACTIVITY_LINE, 
 	 	ORDER_DATE, 
 	 	ORDER_DT, 
 	 	ORDER_STATUS, 
 	 	ORDER_STATUS_DESC, 
 	 	ACTIVITY_STATUS, 
 	 	ACTIVITY_STATUS_DESC, 
 	 	CUSTOMER_PO, 
 	 	CUSTOMER_PO_LINE, 
 	 	LINE_NUMBER, 
 	 	DELIVERY_TYPE, 
 	 	ITEM, 
 	 	ORDERED_QTY, 
 	 	DELIVERED_QTY, 
 	 	TO_BE_DEL_QTY, 
 	 	TRANSACTION_TYPE, 
 	 	INVOICE_DATE, 
 	 	COST_LINE_STATUS, 
 	 	INVOICE_STATUS
        FROM source_data
    ),
    type_data as (
        SELECT
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        SERVICE_ORDER_NO, 
 	 	CAST(ACTIVITY_LINE AS DOUBLE) AS ACTIVITY_LINE, 
 	 	CAST(ORDER_DATE AS TIMESTAMP_NTZ) AS ORDER_DATE, 
 	 	CAST(ORDER_DT AS TIMESTAMP_NTZ) AS ORDER_DT, 
 	 	CAST(ORDER_STATUS AS DOUBLE) AS ORDER_STATUS, 
 	 	ORDER_STATUS_DESC, 
 	 	CAST(ACTIVITY_STATUS AS DOUBLE) AS ACTIVITY_STATUS, 
 	 	ACTIVITY_STATUS_DESC, 
 	 	CUSTOMER_PO, 
 	 	CUSTOMER_PO_LINE, 
 	 	CAST(LINE_NUMBER AS DOUBLE) AS LINE_NUMBER, 
 	 	DELIVERY_TYPE, 
 	 	ITEM, 
 	 	CAST(ORDERED_QTY AS NUMBER(38,0)) AS ORDERED_QTY, 
 	 	CAST(DELIVERED_QTY AS DOUBLE) AS DELIVERED_QTY, 
 	 	CAST(TO_BE_DEL_QTY AS DOUBLE) AS TO_BE_DEL_QTY, 
 	 	TRANSACTION_TYPE, 
 	 	CAST(INVOICE_DATE AS TIMESTAMP_NTZ) AS INVOICE_DATE, 
 	 	COST_LINE_STATUS, 
 	 	INVOICE_STATUS
        FROM transform_data
    )
    SELECT * FROM type_data