/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='ZCDV_T_CMTU058_CAWN',
    	  unique_key = ['ATINN',
    'ATZHL',
    'ADZHL'],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') as MANDT,
		try_variant_get(JSONFIELD, '$["Atinn"]', 'STRING') as ATINN,
		try_variant_get(JSONFIELD, '$["Atzhl"]', 'STRING') as ATZHL,
		try_variant_get(JSONFIELD, '$["Adzhl"]', 'STRING') as ADZHL,
		try_variant_get(JSONFIELD, '$["Atwrt"]', 'STRING') as ATWRT,
		try_variant_get(JSONFIELD, '$["Atflv"]', 'STRING') as ATFLV,
		try_variant_get(JSONFIELD, '$["Atflb"]', 'STRING') as ATFLB,
		try_variant_get(JSONFIELD, '$["Atcod"]', 'STRING') as ATCOD,
		try_variant_get(JSONFIELD, '$["Atstd"]', 'STRING') as ATSTD,
		try_variant_get(JSONFIELD, '$["Atawe"]', 'STRING') as ATAWE,
		try_variant_get(JSONFIELD, '$["Ataw1"]', 'STRING') as ATAW1,
		try_variant_get(JSONFIELD, '$["Atidn"]', 'STRING') as ATIDN,
		try_variant_get(JSONFIELD, '$["Spras"]', 'STRING') as SPRAS,
		try_variant_get(JSONFIELD, '$["Txtnr"]', 'STRING') as TXTNR,
		try_variant_get(JSONFIELD, '$["Datuv"]', 'STRING') as DATUV,
		try_variant_get(JSONFIELD, '$["Techv"]', 'STRING') as TECHV,
		try_variant_get(JSONFIELD, '$["Aennr"]', 'STRING') as AENNR,
		try_variant_get(JSONFIELD, '$["Lkenz"]', 'STRING') as LKENZ,
		try_variant_get(JSONFIELD, '$["Dokar"]', 'STRING') as DOKAR,
		try_variant_get(JSONFIELD, '$["Doknr"]', 'STRING') as DOKNR,
		try_variant_get(JSONFIELD, '$["Dokvr"]', 'STRING') as DOKVR,
		try_variant_get(JSONFIELD, '$["Doktl"]', 'STRING') as DOKTL,
		try_variant_get(JSONFIELD, '$["Atzhh"]', 'STRING') as ATZHH,
		try_variant_get(JSONFIELD, '$["Knobj"]', 'STRING') as KNOBJ,
		try_variant_get(JSONFIELD, '$["Atwhi"]', 'STRING') as ATWHI,
		try_variant_get(JSONFIELD, '$["Attlv"]', 'STRING') as ATTLV,
		try_variant_get(JSONFIELD, '$["Attlb"]', 'STRING') as ATTLB,
		try_variant_get(JSONFIELD, '$["Atprz"]', 'STRING') as ATPRZ,
		try_variant_get(JSONFIELD, '$["Atinc"]', 'STRING') as ATINC,
		try_variant_get(JSONFIELD, '$["Atvpl"]', 'STRING') as ATVPL,
		try_variant_get(JSONFIELD, '$["Datub"]', 'STRING') as DATUB
	from {{ source('SAPAPI','ZCDV_T_CMTU058_CAWN') }}
	{% if is_incremental() %}WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY ATINN,ATZHL,ADZHL ORDER BY _FILENAME DESC, _FILEDATE DESC )) = 1

	),
	
	transform_data as (
	SELECT 
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`MANDT`, 
 	 	`ATINN`, 
 	 	`ATZHL`, 
 	 	`ADZHL`, 
 	 	`ATWRT`, 
 	 	`ATFLV`, 
 	 	`ATFLB`, 
 	 	`ATCOD`, 
 	 	`ATSTD`, 
 	 	`ATAWE`, 
 	 	`ATAW1`, 
 	 	`ATIDN`, 
 	 	`SPRAS`, 
 	 	`TXTNR`, 
 	 	`DATUV`, 
 	 	`TECHV`, 
 	 	`AENNR`, 
 	 	`LKENZ`, 
 	 	`DOKAR`, 
 	 	`DOKNR`, 
 	 	`DOKVR`, 
 	 	`DOKTL`, 
 	 	`ATZHH`, 
 	 	`KNOBJ`, 
 	 	`ATWHI`, 
 	 	`ATTLV`, 
 	 	`ATTLB`, 
 	 	`ATPRZ`, 
 	 	`ATINC`, 
 	 	`ATVPL`, 
 	 	`DATUB`
	from source_data
	),
	
	type_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		AUDIT_LOG_ID,
        _ROW_HASH,
		`MANDT`, 
 	 	`ATINN`, 
 	 	`ATZHL`, 
 	 	`ADZHL`, 
 	 	`ATWRT`, 
 	 	`ATFLV`, 
 	 	`ATFLB`, 
 	 	`ATCOD`, 
 	 	`ATSTD`, 
 	 	`ATAWE`, 
 	 	`ATAW1`, 
 	 	`ATIDN`, 
 	 	`SPRAS`, 
 	 	`TXTNR`, 
 	 	`DATUV`, 
 	 	`TECHV`, 
 	 	`AENNR`, 
 	 	`LKENZ`, 
 	 	`DOKAR`, 
 	 	`DOKNR`, 
 	 	`DOKVR`, 
 	 	`DOKTL`, 
 	 	`ATZHH`, 
 	 	`KNOBJ`, 
 	 	`ATWHI`, 
 	 	`ATTLV`, 
 	 	`ATTLB`, 
 	 	`ATPRZ`, 
 	 	`ATINC`, 
 	 	`ATVPL`, 
 	 	`DATUB`
	from transform_data
	)

	select * from type_data