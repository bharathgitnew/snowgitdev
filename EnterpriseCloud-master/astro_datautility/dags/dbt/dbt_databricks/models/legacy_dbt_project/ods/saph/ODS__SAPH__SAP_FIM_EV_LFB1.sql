

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='insert_overwrite',
	  alias='SAP_FIM_EV_LFB1',
	  transient=false,
	  enabled=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["LIFNR"]', 'STRING') AS `LIFNR`,
 	 	try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`,
 	 	try_variant_get(JSONFIELD, '$["PERNR"]', 'STRING') AS `PERNR`,
 	 	try_variant_get(JSONFIELD, '$["ERDAT"]', 'STRING') AS `ERDAT`,
 	 	try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS `ERNAM`,
 	 	try_variant_get(JSONFIELD, '$["SPERR"]', 'STRING') AS `SPERR`,
 	 	try_variant_get(JSONFIELD, '$["LOEVM"]', 'STRING') AS `LOEVM`,
 	 	try_variant_get(JSONFIELD, '$["ZUAWA"]', 'STRING') AS `ZUAWA`,
 	 	try_variant_get(JSONFIELD, '$["AKONT"]', 'STRING') AS `AKONT`,
 	 	try_variant_get(JSONFIELD, '$["BEGRU"]', 'STRING') AS `BEGRU`,
 	 	try_variant_get(JSONFIELD, '$["ZAHLS"]', 'STRING') AS `ZAHLS`,
 	 	try_variant_get(JSONFIELD, '$["ZTERM"]', 'STRING') AS `ZTERM`,
 	 	try_variant_get(JSONFIELD, '$["ZSABE"]', 'STRING') AS `ZSABE`,
 	 	try_variant_get(JSONFIELD, '$["KVERM"]', 'STRING') AS `KVERM`,
 	 	try_variant_get(JSONFIELD, '$["LNRZE"]', 'STRING') AS `LNRZE`,
 	 	try_variant_get(JSONFIELD, '$["LNRZB"]', 'STRING') AS `LNRZB`,
 	 	try_variant_get(JSONFIELD, '$["ZWELS"]', 'STRING') AS `ZWELS`,
 	 	try_variant_get(JSONFIELD, '$["HBKID"]', 'STRING') AS `HBKID`,
 	 	try_variant_get(JSONFIELD, '$["XVERR"]', 'STRING') AS `XVERR`,
 	 	try_variant_get(JSONFIELD, '$["TLFXS"]', 'STRING') AS `TLFXS`,
 	 	try_variant_get(JSONFIELD, '$["INTAD"]', 'STRING') AS `INTAD`,
 	 	try_variant_get(JSONFIELD, '$["QSREC"]', 'STRING') AS `QSREC`,
 	 	try_variant_get(JSONFIELD, '$["QSZNR"]', 'STRING') AS `QSZNR`,
 	 	try_variant_get(JSONFIELD, '$["CERDT"]', 'STRING') AS `CERDT`,
 	 	try_variant_get(JSONFIELD, '$["MINDK"]', 'STRING') AS `MINDK`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_FIM_EV_LFB1') }}
	    WHERE regexp_extract(_FILENAME,'\\d{14}') = (SELECT MAX(regexp_extract(_filename,'\\d{14}')) from {{ source('SAPH', 'SAP_FIM_EV_LFB1') }})
	),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`LIFNR`,
 	 	`BUKRS`,
 	 	`PERNR`,
 	 	`ERDAT`,
 	 	`ERNAM`,
 	 	`SPERR`,
 	 	`LOEVM`,
 	 	`ZUAWA`,
 	 	`AKONT`,
 	 	`BEGRU`,
 	 	`ZAHLS`,
 	 	`ZTERM`,
 	 	`ZSABE`,
 	 	`KVERM`,
 	 	`LNRZE`,
 	 	`LNRZB`,
 	 	`ZWELS`,
 	 	`HBKID`,
 	 	`XVERR`,
 	 	`TLFXS`,
 	 	`INTAD`,
 	 	`QSREC`,
 	 	`QSZNR`,
 	 	`CERDT`,
 	 	`MINDK`,
 	 	`DELFLAG`,
 	 	`CDCHANGENR`,
 	 	`PSL_INSDATE`,
 	 	`PSL_UPDDATE`
	from source_data
	),

	type_data as (
	SELECT
		cast(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		cast(_FILENAME as varchar(128)) as _FILENAME,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
		CAST(`LIFNR` AS NVARCHAR) AS `LIFNR`,
 	 	CAST(`BUKRS` AS NVARCHAR) AS `BUKRS`,
 	 	CAST(`PERNR` AS VARCHAR) AS `PERNR`,
 	 	CAST(`ERDAT` AS TIMESTAMP) AS `ERDAT`,
 	 	CAST(`ERNAM` AS NVARCHAR) AS `ERNAM`,
 	 	CAST(`SPERR` AS NVARCHAR) AS `SPERR`,
 	 	CAST(`LOEVM` AS NVARCHAR) AS `LOEVM`,
 	 	CAST(`ZUAWA` AS NVARCHAR) AS `ZUAWA`,
 	 	CAST(`AKONT` AS NVARCHAR) AS `AKONT`,
 	 	CAST(`BEGRU` AS NVARCHAR) AS `BEGRU`,
 	 	CAST(`ZAHLS` AS NVARCHAR) AS `ZAHLS`,
 	 	CAST(`ZTERM` AS NVARCHAR) AS `ZTERM`,
 	 	CAST(`ZSABE` AS NVARCHAR) AS `ZSABE`,
 	 	CAST(`KVERM` AS NVARCHAR) AS `KVERM`,
 	 	CAST(`LNRZE` AS NVARCHAR) AS `LNRZE`,
 	 	CAST(`LNRZB` AS NVARCHAR) AS `LNRZB`,
 	 	CAST(`ZWELS` AS NVARCHAR) AS `ZWELS`,
 	 	CAST(`HBKID` AS NVARCHAR) AS `HBKID`,
 	 	CAST(`XVERR` AS NVARCHAR) AS `XVERR`,
 	 	CAST(`TLFXS` AS NVARCHAR) AS `TLFXS`,
 	 	CAST(`INTAD` AS NVARCHAR) AS `INTAD`,
 	 	CAST(`QSREC` AS NVARCHAR) AS `QSREC`,
 	 	CAST(`QSZNR` AS NVARCHAR) AS `QSZNR`,
 	 	CAST(`CERDT` AS TIMESTAMP) AS `CERDT`,
 	 	CAST(`MINDK` AS NVARCHAR) AS `MINDK`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	CAST(`CDCHANGENR` AS NVARCHAR) AS `CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

