{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='SAPAPI_ZCDV_T_CMTU057_INOB',
    	  unique_key = [''],
    	  transient=false,
		  tags = ['daily_12am']	
) }} 

	with source_data as ( 
    SELECT
        _FILENAME,
        _FILEDATE,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["CUOBJ"]', 'STRING') AS CUOBJ,
		try_variant_get(JSONFIELD, '$["KLART"]', 'STRING') AS KLART,
		try_variant_get(JSONFIELD, '$["OBTAB"]', 'STRING') AS OBTAB,
		try_variant_get(JSONFIELD, '$["OBJEK"]', 'STRING') AS OBJEK,
		try_variant_get(JSONFIELD, '$["ROBTAB"]', 'STRING') AS ROBTAB,
		try_variant_get(JSONFIELD, '$["ROBJEK"]', 'STRING') AS ROBJEK,
		try_variant_get(JSONFIELD, '$["CLINT"]', 'STRING') AS CLINT,
		try_variant_get(JSONFIELD, '$["STATU"]', 'STRING') AS STATU,
		try_variant_get(JSONFIELD, '$["CUCOZHL"]', 'STRING') AS CUCOZHL,
		try_variant_get(JSONFIELD, '$["PARENT"]', 'STRING') AS PARENT,
		try_variant_get(JSONFIELD, '$["ROOT"]', 'STRING') AS ROOT,
		try_variant_get(JSONFIELD, '$["EXPERTE"]', 'STRING') AS EXPERTE,
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS MATNR,
		try_variant_get(JSONFIELD, '$["DATUV"]', 'STRING') AS DATUV,
		try_variant_get(JSONFIELD, '$["TECHS"]', 'STRING') AS TECHS
	from {{ source('SAPH','SAP_ZZM_EV_INOB') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_ZZM_EV_INOB'
        )
	QUALIFY ROW_NUMBER() OVER ( PARTITION BY CUOBJ ORDER BY _FILEDATE DESC, _UPLOADDATE DESC) = 1
	),
	
	transform_data as (
    SELECT
        _FILENAME AS _FILENAME,
        _FILEDATE AS _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		MANDT as MANDT,
		LPAD(coalesce(`CUOBJ`,'', 0),18,'0') as `CUOBJ`,
		LPAD(coalesce(`KLART`,'', 0),3,'0') as `KLART`,
		OBTAB as OBTAB,
		OBJEK as OBJEK,
		coalesce(`ROBTAB`,'', 0) as `ROBTAB`,
		coalesce(`ROBJEK`,'', 0) as `ROBJEK`,
		LPAD(coalesce(`CLINT`,'', 0),10,'0') as `CLINT`,
		coalesce(`STATU`,'', 0) as `STATU`,
		LPAD(coalesce(`CUCOZHL`,'', 0),4,'0') as `CUCOZHL`,
		LPAD(coalesce(`PARENT`,'', 0),18,'0') as `PARENT`,
		LPAD(coalesce(`ROOT`,'', 0),18,'0') as `ROOT`,
		coalesce(`EXPERTE`,'', 0) as `EXPERTE`,
		coalesce(`MATNR`,'', 0) as `MATNR`,
		LPAD(coalesce(`DATUV`,'', 0),8,'0') as `DATUV`,
		coalesce(`TECHS`,'', 0) as `TECHS`
    FROM source_data 
),

type_data as (
    SELECT
		CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        CAST(_AUDIT_LOG_ID as VARCHAR(128)) as _AUDIT_LOG_ID,
        CAST(_ROW_HASH as VARCHAR(128)) as _ROW_HASH,
		MANDT,
		CUOBJ,
		KLART,
		OBTAB,
		OBJEK,
		ROBTAB,
		ROBJEK,
		CLINT,
		STATU,
		CUCOZHL,
		PARENT,
		ROOT,
		EXPERTE,
		MATNR,
		DATUV,
		TECHS
    FROM transform_data 
)

	select * from type_data