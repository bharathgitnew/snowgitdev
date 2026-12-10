/************
Model file generated from Python utility
*************/

{{ config(
	materialized='incremental',
	incremental_strategy='insert_overwrite',
	alias='BULKBILLING_LIST',
	transient=false
) }}

with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		try_variant_get(JSONFIELD, '$["DocumentNo"]', 'STRING') AS DOCUMENTNO,
		try_variant_get(JSONFIELD, '$["DocumentItemNo"]', 'STRING') AS DOCUMENTITEMNO,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["RequestedDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS REQUESTEDDATE,
		try_variant_get(JSONFIELD, '$["RequesterEID"]', 'STRING') AS REQUESTEREID,
		try_variant_get(JSONFIELD, '$["RequesterName"]', 'STRING') AS REQUESTERNAME,
		try_variant_get(JSONFIELD, '$["Status"]', 'STRING') AS STATUS,
		REGEXP_REPLACE(try_variant_get(JSONFIELD, '$["ProcessingDate"]', 'STRING'), '\/Date\\(|\\)\/', '')::TIMESTAMP_NTZ AS PROCESSINGDATE,
		try_variant_get(JSONFIELD, '$["Remarks"]', 'STRING') AS REMARKS,
		try_variant_get(JSONFIELD, '$["MaterialNumber"]', 'STRING') AS MATERIALNUMBER,
		try_variant_get(JSONFIELD, '$["QTY"]', 'NUMBER(38,10)') AS QTY,
		try_variant_get(JSONFIELD, '$["NetValue"]', 'NUMBER(38,10)') AS NETVALUE,
		try_variant_get(JSONFIELD, '$["TransactionID"]', 'STRING') AS TRANSACTIONID,
		try_variant_get(JSONFIELD, '$["TransactionItemID"]', 'STRING') AS TRANSACTIONITEMID,
		try_variant_get(JSONFIELD, '$["RefTransactionID"]', 'STRING') AS REFTRANSACTIONID,
		try_variant_get(JSONFIELD, '$["WFTaskID"]', 'STRING') AS WFTASKID
	FROM {{ source("OUTSYSTEMS", "BULKBILLING_LIST") }}
WHERE
	_FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('OUTSYSTEMS', 'BULKBILLING_LIST') }} ) 
),

transform_data as (
	SELECT
		_FILEDATE AS _FILEDATE,
		_FILENAME AS _FILENAME,
		_UPLOADDATE AS _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me') AS _ROW_HASH,
		DOCUMENTNO,
		DOCUMENTITEMNO,
		REQUESTEDDATE,
		REQUESTEREID,
		REQUESTERNAME,
		STATUS,
		PROCESSINGDATE,
		REMARKS,
		MATERIALNUMBER,
		QTY,
		NETVALUE,
		TRANSACTIONID,
		TRANSACTIONITEMID,
		REFTRANSACTIONID,
		WFTASKID
	FROM source_data
),

type_data as (
	SELECT
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		_FILENAME,
		_UPLOADDATE,
		CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
		CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		DOCUMENTNO,
		DOCUMENTITEMNO,
		CAST(REQUESTEDDATE AS TIMESTAMP_NTZ) AS REQUESTEDDATE,
		REQUESTEREID,
		REQUESTERNAME,
		STATUS,
		CAST(PROCESSINGDATE AS TIMESTAMP_NTZ) AS PROCESSINGDATE,
		REMARKS,
		MATERIALNUMBER,
		CAST(QTY AS NUMBER(38,10)) AS QTY,
		CAST(NETVALUE AS NUMBER(38,10)) AS NETVALUE,
		TRANSACTIONID,
		TRANSACTIONITEMID,
		REFTRANSACTIONID,
		WFTASKID
	FROM transform_data
)

SELECT * FROM type_data