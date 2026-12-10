{{ config(
    	  materialized='incremental',
    	  incremental_strategy='merge',
    	  alias='SAP_US_PPT_EV_AUAK',
    	  unique_key = ['BELNR'],
          tags=["on_demand"],
    	  transient=false	
) }} 

with source_data as (
SELECT
	try_variant_get(JSONFIELD, '$["ABRNR"]', 'STRING') AS `ABRNR`, 
 	try_variant_get(JSONFIELD, '$["BELNR"]', 'STRING') AS `BELNR`, 
 	try_variant_get(JSONFIELD, '$["BLDAT"]', 'STRING') AS `BLDAT`, 
 	try_variant_get(JSONFIELD, '$["BUDAT"]', 'STRING') AS `BUDAT`, 
 	try_variant_get(JSONFIELD, '$["BUGJAHR"]', 'STRING') AS `BUGJAHR`, 
 	try_variant_get(JSONFIELD, '$["BUKRS"]', 'STRING') AS `BUKRS`, 
 	try_variant_get(JSONFIELD, '$["BUPERIO"]', 'STRING') AS `BUPERIO`, 
 	try_variant_get(JSONFIELD, '$["CO_VAART"]', 'STRING') AS `CO_VAART`, 
 	try_variant_get(JSONFIELD, '$["CPUDT"]', 'STRING') AS `CPUDT`, 
 	try_variant_get(JSONFIELD, '$["GJAHR"]', 'STRING') AS `GJAHR`, 
 	try_variant_get(JSONFIELD, '$["KOKRS"]', 'STRING') AS `KOKRS`, 
 	try_variant_get(JSONFIELD, '$["KURST"]', 'STRING') AS `KURST`, 
 	try_variant_get(JSONFIELD, '$["OBJNR"]', 'STRING') AS `OBJNR`, 
 	try_variant_get(JSONFIELD, '$["PERIO"]', 'STRING') AS `PERIO`, 
 	try_variant_get(JSONFIELD, '$["SAPRL"]', 'STRING') AS `SAPRL`, 
 	try_variant_get(JSONFIELD, '$["VERSN"]', 'STRING') AS `VERSN`, 
 	try_variant_get(JSONFIELD, '$["WRTTP"]', 'STRING') AS `WRTTP`, 
 	try_variant_get(JSONFIELD, '$["WSDAT"]', 'STRING') AS `WSDAT`, 
    try_variant_get(JSONFIELD, '$["TIMESTMP"]', 'STRING') AS `TIMESTMP`,  
 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`, 
 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`, 
 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`,
	_FILEDATE,
	_FILENAME
FROM {{ source('SAPH','SAP_US_PPT_EV_AUAK') }}
{% if is_incremental() %} WHERE _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}), '1970-01-01') {% endif %}
QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["BELNR"]', 'STRING') ORDER BY _FILEDATE DESC )) = 1
),
	
transform_data as (
SELECT 
	_FILEDATE,
	_FILENAME,
	'{{ invocation_id }}' AS _AUDIT_LOG_ID,
    SHA2('hash_me') as _ROW_HASH, -- Adds column to table on full refresh.
    ABRNR, 
 	BELNR, 
 	BLDAT, 
 	BUDAT, 
 	BUGJAHR, 
 	BUKRS, 
 	BUPERIO, 
 	CO_VAART, 
 	CPUDT, 
 	GJAHR, 
 	KOKRS, 
 	KURST, 
 	OBJNR, 
 	PERIO, 
 	SAPRL, 
 	VERSN, 
 	WRTTP, 
 	WSDAT, 
    TIMESTMP,  
 	DELFLAG, 
 	PSL_INSDATE, 
 	PSL_UPDDATE
FROM source_data
),
	
type_data as (
SELECT
    CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
	CAST(_FILENAME as varchar(128)) as _FILENAME,
    CAST(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
    CAST(_ROW_HASH as varchar(128)) as _ROW_HASH,
    ABRNR, 
 	BELNR, 
 	BLDAT, 
 	BUDAT, 
 	BUGJAHR, 
 	BUKRS, 
 	BUPERIO, 
 	CO_VAART, 
 	CPUDT, 
 	GJAHR, 
 	KOKRS, 
 	KURST, 
 	OBJNR, 
 	PERIO, 
 	SAPRL, 
 	VERSN, 
 	WRTTP, 
 	WSDAT, 
    CAST(`TIMESTMP` AS DOUBLE) AS `TIMESTMP`, 
 	DELFLAG, 
 	PSL_INSDATE, 
 	PSL_UPDDATE
from transform_data
)

select * from type_data