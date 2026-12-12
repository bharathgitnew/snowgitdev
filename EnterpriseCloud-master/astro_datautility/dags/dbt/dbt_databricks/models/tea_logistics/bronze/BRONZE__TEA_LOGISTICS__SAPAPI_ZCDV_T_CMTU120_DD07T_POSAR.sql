/************
	Model file generated from SAPAPIUtility
	*************/


	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
        tags=["insert_overwrite_tea_logistics"],
    	  alias='SAPAPI_ZCDV_T_CMTU120_DD07T_POSAR',
    	  unique_key = [''],
    	  transient=false
) }}

	with source_data as (
    SELECT
        _FILEDATE,
        _FILENAME,
		try_variant_get(JSONFIELD, '$["MANDT"]', 'STRING') AS MANDT,
		try_variant_get(JSONFIELD, '$["DOMNAME"]', 'STRING') AS DOMNAME,
		try_variant_get(JSONFIELD, '$["DDLANGUAGE"]', 'STRING') AS DDLANGUAGE,
		try_variant_get(JSONFIELD, '$["AS4LOCAL"]', 'STRING') AS AS4LOCAL,
		try_variant_get(JSONFIELD, '$["VALPOS"]', 'STRING') AS VALPOS,
		try_variant_get(JSONFIELD, '$["AS4VERS"]', 'STRING') AS AS4VERS,
		try_variant_get(JSONFIELD, '$["DDTEXT"]', 'STRING') AS DDTEXT,
		try_variant_get(JSONFIELD, '$["DOMVALLD"]', 'STRING') AS DOMVALLD,
		try_variant_get(JSONFIELD, '$["DOMVALHD"]', 'STRING') AS DOMVALHD,
		try_variant_get(JSONFIELD, '$["DOMVALUE_L"]', 'STRING') AS DOMVALUEL
    from {{ source('SAPH','SAP_SDM_EV_DD07T_GMX') }}
	    WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_SDM_EV_DD07T_GMX'
        )
		AND try_variant_get(JSONFIELD, '$["DDLANGUAGE"]', 'STRING')='EN' --Changes as a part of GMX migration
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY AS4LOCAL,AS4VERS,DDLANGUAGE,DOMNAME,VALPOS ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),

	transform_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        DOMNAME as DOMNAME,
        DDLANGUAGE as DDLANGUAGE,
        AS4LOCAL as AS4LOCAL,
        VALPOS as VALPOS,
        AS4VERS as AS4VERS,
        DDTEXT as DDTEXT,
        DOMVALLD as DOMVALLD,
        DOMVALHD as DOMVALHD,
        DOMVALUEL as DOMVALUEL
FROM source_data
),

type_data as (
    SELECT
        _Filename AS _Filename,
        _Filedate AS _Filedate,
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        DOMNAME,
        DDLANGUAGE,
        AS4LOCAL,
        VALPOS,
        AS4VERS,
        DDTEXT,
        DOMVALLD,
        DOMVALHD,
        DOMVALUEL
FROM transform_data
)

	select * from type_data