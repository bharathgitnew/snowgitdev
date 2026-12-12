/************
	Model file generated from SAPAPIUtility 
	*************/

	-- disabled due to no SAP data
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='merge',
    	  alias='SAPAPI_ZCDV_T_CMTU086_A919',
    	  unique_key = ['KAPPL',
    'KSCHL',
    'VKORG',
    'AUGRU',
    'KFRST',
    'DATBI'],
    	  transient=false	
) }} 

	with source_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["KAPPL"]', 'STRING') AS KAPPL, 
 	 	try_variant_get(JSONFIELD, '$["KSCHL"]', 'STRING') AS KSCHL, 
 	 	try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING') AS VKORG, 
 	 	try_variant_get(JSONFIELD, '$["AUGRU"]', 'STRING') AS AUGRU, 
 	 	try_variant_get(JSONFIELD, '$["KFRST"]', 'STRING') AS KFRST, 
 	 	try_variant_get(JSONFIELD, '$["DATBI"]', 'STRING') AS DATBI, 
 	 	try_variant_get(JSONFIELD, '$["DATAB"]', 'STRING') AS DATAB, 
 	 	try_variant_get(JSONFIELD, '$["KBSTAT"]', 'STRING') AS KBSTAT, 
 	 	try_variant_get(JSONFIELD, '$["KNUMH"]', 'STRING') AS KNUMH, 
 	 	try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS update_date
	from {{ source('SAPAPI', 'ZCDV_T_CMTU086_A919') }}
	WHERE 1=2
/* Adding false filter to the model so that we can enable it for DBT Project Consolidation, related to changes in k-card 34754 */
	--{% if is_tel_incremental() %}WHERE  _FILEDATE > IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}:1970-01-01'){% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["KAPPL"]', 'STRING'),try_variant_get(JSONFIELD, '$["KSCHL"]', 'STRING'),try_variant_get(JSONFIELD, '$["VKORG"]', 'STRING'),try_variant_get(JSONFIELD, '$["AUGRU"]', 'STRING'),try_variant_get(JSONFIELD, '$["KFRST"]', 'STRING'),try_variant_get(JSONFIELD, '$["DATBI"]', 'STRING')  ORDER BY _FILENAME DESC, _FILEDATE DESC )) = 1

	),
	
	transform_data as (
	SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        KAPPL,
        KSCHL,
        VKORG,
        AUGRU,
        KFRST,
        DATBI,
        DATAB,
        KBSTAT,
        KNUMH,
        update_date
from source_data
	),
	
	type_data as (
	SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        KAPPL,
        KSCHL,
        VKORG,
        AUGRU,
        KFRST,
        DATBI,
        DATAB,
        KBSTAT,
        KNUMH,
        update_date
from transform_data
	)

	select * from type_data