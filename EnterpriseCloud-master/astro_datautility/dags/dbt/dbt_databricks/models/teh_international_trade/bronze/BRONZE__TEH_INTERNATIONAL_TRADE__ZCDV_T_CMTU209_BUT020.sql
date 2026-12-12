/************
	Model file generated from SAPAPIUtility
	*************/


	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='ZCDV_T_CMTU209_BUT020',
    	  transient=false
) }}

	with source_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["Client"]', 'STRING') AS CLIENT,
		try_variant_get(JSONFIELD, '$["PARTNER"]', 'STRING') AS PARTNER,
		try_variant_get(JSONFIELD, '$["ADDRNUMBER"]', 'STRING') AS ADDRNUMBER,
		try_variant_get(JSONFIELD, '$["XDFADR"]', 'STRING') AS XDFADR,
		try_variant_get(JSONFIELD, '$["Adext"]', 'STRING') AS ADEXT,
		try_variant_get(JSONFIELD, '$["Nation"]', 'STRING') AS NATION,
		try_variant_get(JSONFIELD, '$["Guid"]', 'STRING') AS GUID,
		try_variant_get(JSONFIELD, '$["MOVE_ADDR"]', 'STRING') AS MOVEADDR,
		try_variant_get(JSONFIELD, '$["DATE_FROM"]', 'STRING') AS DATEFROM,
		try_variant_get(JSONFIELD, '$["ADDRESS_GUID"]', 'STRING') AS ADDRESSGUID,
		try_variant_get(JSONFIELD, '$["ADDR_VALID_FROM"]', 'STRING') AS ADDRVALIDFROM,
		try_variant_get(JSONFIELD, '$["ADDR_VALID_TO"]', 'STRING') AS ADDRVALIDTO,
		try_variant_get(JSONFIELD, '$["ADDR_MOVE_DATE"]', 'STRING') AS ADDRMOVEDATE,
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE
    FROM {{ source('SAPH','SAP_ZZM_EV_BUT020_GMX') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_ZZM_EV_BUT020_GMX'
        )
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY ADDRNUMBER, CLIENT, PARTNER ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),

	transform_data as (
    SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		_FILEDATE AS _FILEDATE,
        _FILENAME AS _FILENAME,
		CLIENT as CLIENT,
		PARTNER as PARTNER,
		ADDRNUMBER as ADDRNUMBER,
		CASE WHEN `XDFADR`='X' THEN 'true' ELSE 'false' END AS `XDFADR`,
		ADEXT as ADEXT,
		NATION as NATION,
		GUID as GUID,
		COALESCE(`MOVEADDR`,'') AS `MOVEADDR`,
		REGEXP_REPLACE(try_to_date(`DATEFROM`),'-','') AS `DATEFROM`,
		substr(lower(`ADDRESSGUID`),1,8) || '-' || substr(lower(`ADDRESSGUID`),9,4) || '-' || substr(lower(`ADDRESSGUID`),13,4) || '-' || substr(lower(`ADDRESSGUID`),17,4) || '-' || substr(lower(`ADDRESSGUID`),21) as `ADDRESSGUID`,
		ADDRVALIDFROM as ADDRVALIDFROM,
		ADDRVALIDTO as ADDRVALIDTO,
		ADDRMOVEDATE as ADDRMOVEDATE,
		UPDATE_DATE as UPDATE_DATE
    FROM source_data
),

type_data as (
    SELECT
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
		CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
		CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
		CLIENT,
		PARTNER,
		ADDRNUMBER,
		XDFADR,
		ADEXT,
		NATION,
		GUID,
		MOVEADDR,
		DATEFROM,
		ADDRESSGUID,
		ADDRVALIDFROM,
		ADDRVALIDTO,
		ADDRMOVEDATE,
		UPDATE_DATE
    FROM transform_data
)

	select * from type_data