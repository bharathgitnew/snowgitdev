/************
    Model file generated from SAPAPIUtility 
    *************/
    
    
    {{ config(
          materialized='tel_incremental',
          incremental_strategy='insert_overwrite',
          alias='SAPAPI_ZCDV_T_CMTU250_ZSDT0167',
          transient=false    
) }} 
    
    with source_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
        _UPLOADDATE,
		try_variant_get(JSONFIELD, '$["ZOZZZ"]', 'STRING') as ZOZZZ,
		try_variant_get(JSONFIELD, '$["ZDZZZ"]', 'STRING') as ZDZZZ,
		try_variant_get(JSONFIELD, '$["ZDIZZ"]', 'STRING') as ZDIZZ,
		try_variant_get(JSONFIELD, '$["ZSLZZ"]', 'STRING') as ZSLZZ,
		try_variant_get(JSONFIELD, '$["ZLST"]', 'STRING') as ZLST,
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') as MATNR,
		try_variant_get(JSONFIELD, '$["ZRQZZ"]', 'STRING') as ZRQZZ,
		try_variant_get(JSONFIELD, '$["ZBUZZ"]', 'STRING') as ZBUZZ,
		try_variant_get(JSONFIELD, '$["ZGDOLS"]', 'STRING') as ZGDOLS,
		try_variant_get(JSONFIELD, '$["ZTOEZ"]', 'STRING') as ZTOEZ,
		try_variant_get(JSONFIELD, '$["ZCCIIM"]', 'STRING') as ZCCIIM,
		try_variant_get(JSONFIELD, '$["ZSCWN"]', 'STRING') as ZSCWN,
		try_variant_get(JSONFIELD, '$["DEL_FLG"]', 'STRING') as DEL_FLG,
		try_variant_get(JSONFIELD, '$["C_DATE"]', 'STRING') as C_DATE,
		try_variant_get(JSONFIELD, '$["C_TIME"]', 'STRING') as C_TIME,
		try_variant_get(JSONFIELD, '$["C_USER"]', 'STRING') as C_USER,
		try_variant_get(JSONFIELD, '$["C_PGM"]', 'STRING') as C_PGM,
		try_variant_get(JSONFIELD, '$["U_DATE"]', 'STRING') as U_DATE,
		try_variant_get(JSONFIELD, '$["U_TIME"]', 'STRING') as U_TIME,
		try_variant_get(JSONFIELD, '$["U_USER"]', 'STRING') as U_USER,
		try_variant_get(JSONFIELD, '$["U_PGM"]', 'STRING') as U_PGM
	from {{ source('SAPH','SAP_SDT_EV_ZSDT0167_GMX') }}
	WHERE _FILEDATE::STRING = (
        SELECT MAX(RUN_TIME)::STRING
        FROM {{ source('SAPH', 'CONTROLTABLE') }}
        WHERE TABLE_NAME = 'SAP_SDT_EV_ZSDT0167_GMX'
        )
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["ZOZZZ"]', 'STRING'),try_variant_get(JSONFIELD, '$["ZDZZZ"]', 'STRING'),try_variant_get(JSONFIELD, '$["ZDIZZ"]', 'STRING'),try_variant_get(JSONFIELD, '$["ZSLZZ"]', 'STRING') ORDER BY _FILEDATE DESC,_UPLOADDATE DESC )) = 1
	),
    transform_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
        _UPLOADDATE,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        ZOZZZ,
		ZDZZZ,
		LPAD(`ZDIZZ`,6,'0') AS `ZDIZZ`,
 	 	LPAD(`ZSLZZ`,4,'0') AS `ZSLZZ`,
 	 	COALESCE(`ZLST`,'') AS `ZLST`,
		MATNR,
		ZRQZZ,
		ZBUZZ,
		TO_DATE(TRIM(ZGDOLS,'/Date()/'))::VARCHAR as ZGDOLS,
		concat('PT', split_part(TRY_TO_TIME(ZTOEZ),':',1),'H',
		split_part(TRY_TO_TIME(ZTOEZ),':',2),'M',
		split_part(TRY_TO_TIME(ZTOEZ),':',3),'S'
		) AS ZTOEZ,
		coalesce(ZCCIIM,'', 0) as ZCCIIM,
		coalesce( LPAD(ZSCWN,8,'0'),'', 0) as ZSCWN,
		DEL_FLG,
		TO_DATE(TRIM(`C_DATE`,'/Date()/'))::VARCHAR AS `C_DATE`, 
		concat('PT', split_part(TRY_TO_TIME(C_TIME),':',1),'H',
		split_part(TRY_TO_TIME(C_TIME),':',2),'M',
		split_part(TRY_TO_TIME(C_TIME),':',3),'S'
		) as `C_TIME`, 
		`C_USER`, 
		`C_PGM`, 
		TO_DATE(TRIM(`U_DATE`,'/Date()/'))::VARCHAR AS `U_DATE`, 
		concat('PT', split_part(TRY_TO_TIME(U_TIME),':',1),'H',
		split_part(TRY_TO_TIME(U_TIME),':',2),'M',
		split_part(TRY_TO_TIME(U_TIME),':',3),'S'
		) AS U_TIME,
		coalesce(U_USER,'', 0) as U_USER,
		coalesce(U_PGM,'', 0) as U_PGM
        FROM source_data
    ),
    type_data as (
        SELECT
        _FILEDATE,
		_FILENAME,
        _UPLOADDATE,
		_AUDIT_LOG_ID,
        _ROW_HASH,
        `ZOZZZ`, 
 	 	`ZDZZZ`, 
 	 	`ZDIZZ`, 
 	 	`ZSLZZ`, 
 	 	`ZLST`, 
 	 	`MATNR`, 
 	 	`ZRQZZ`, 
 	 	`ZBUZZ`, 
 	 	`ZGDOLS`, 
 	 	`ZTOEZ`, 
 	 	`ZCCIIM`, 
 	 	`ZSCWN`, 
 	 	`DEL_FLG`, 
 	 	`C_DATE`, 
 	 	`C_TIME`, 
 	 	`C_USER`, 
 	 	`C_PGM`, 
 	 	`U_DATE`, 
 	 	`U_TIME`, 
 	 	`U_USER`, 
 	 	`U_PGM`
        FROM transform_data
    )
    SELECT * FROM type_data