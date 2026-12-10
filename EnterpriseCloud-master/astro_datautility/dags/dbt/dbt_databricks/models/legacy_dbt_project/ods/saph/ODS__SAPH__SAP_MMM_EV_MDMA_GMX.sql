

	/************
	Model file generated from gmxDbtTemplateUtility.ipynb
	*************/


	{{ config(
	  materialized='incremental',
	  incremental_strategy='merge',
	  alias='SAP_MMM_EV_MDMA_GMX',
	  unique_key = ['MATNR','BERID'],
	  transient=false,
	  enabled=false
	) }}

	with source_data as (
	SELECT
    	_FILEDATE,
		_FILENAME,
		try_variant_get(JSONFIELD, '$["MaterialCode"]', 'STRING') AS `MATNR`,--Changes as a part of GMX migration
 	 	try_variant_get(JSONFIELD, '$["MRPAreaText"]', 'STRING') AS `BERID_TEXT`,--Changes as a part of GMX migration
 	 	try_variant_get(JSONFIELD, '$["MRPArea"]', 'STRING') AS `BERID`,--Changes as a part of GMX migration
 	 	try_variant_get(JSONFIELD, '$["MRPType2"]', 'STRING') AS `DISMM`,--Changes as a part of GMX migration
 	 	try_variant_get(JSONFIELD, '$["SafetyStock"]', 'STRING') AS `EISBE`,--Changes as a part of GMX migration
 	 	try_variant_get(JSONFIELD, '$["MaximumStockLevel"]', 'STRING') AS `MABST`,--Changes as a part of GMX migration
 	 	try_variant_get(JSONFIELD, '$["ReorderPoint"]', 'STRING') AS `MINBE`,--Changes as a part of GMX migration
 	 	try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS `WERKS`,
 	 	try_variant_get(JSONFIELD, '$["BSTMA"]', 'STRING') AS `BSTMA`,
 	 	try_variant_get(JSONFIELD, '$["LOEKZ"]', 'STRING') AS `LOEKZ`,
 	 	try_variant_get(JSONFIELD, '$["AUTRU"]', 'STRING') AS `AUTRU`,
 	 	try_variant_get(JSONFIELD, '$["PSTAT"]', 'STRING') AS `PSTAT`,
 	 	try_variant_get(JSONFIELD, '$["KZKFK"]', 'STRING') AS `KZKFK`,
 	 	try_variant_get(JSONFIELD, '$["SCM_MATLOCID_GUID16"]', 'STRING') AS `SCM_MATLOCID_GUID16`,
 	 	try_variant_get(JSONFIELD, '$["SCM_MATLOCID_GUID22"]', 'STRING') AS `SCM_MATLOCID_GUID22`,
 	 	try_variant_get(JSONFIELD, '$["DELFLAG"]', 'STRING') AS `DELFLAG`,
 	 	try_variant_get(JSONFIELD, '$["CDCHANGENR"]', 'STRING') AS `CDCHANGENR`,
 	 	try_variant_get(JSONFIELD, '$["PSL_INSDATE"]', 'STRING') AS `PSL_INSDATE`,
 	 	try_variant_get(JSONFIELD, '$["PSL_UPDDATE"]', 'STRING') AS `PSL_UPDDATE`
	from {{ source('SAPH','SAP_MMM_EV_MDMA_GMX') }}
	{% if is_incremental() %}WHERE  _FILENAME > IFNULL((SELECT MAX(_FILENAME) FROM {{ this }}),'1970-01-01') AND try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') IN(3200,3300){% endif %}--Changes as a part of GMX migration
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["MaterialCode"]', 'STRING'),try_variant_get(JSONFIELD, '$["MRPArea"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1
),

	transform_data as (
	SELECT
		_FILEDATE,
		_FILENAME,
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me') as _ROW_HASH,
		`MATNR`,
 	 	`BERID_TEXT`,
 	 	`BERID`,
 	 	`DISMM`,
 	 	`EISBE`,
 	 	`MABST`,
 	 	`MINBE`,
 	 	`WERKS`,
 	 	`BSTMA`,
		Case when `LOEKZ`='X' then 'true' else 'false' end as `LOEKZ`,
		Case when `AUTRU`='X' then 'true' else 'false' end as `AUTRU`,
 	 	`PSTAT`,
		Case when `KZKFK`='X' then 'true' else 'false' end as `KZKFK`,
		substr(lower(`SCM_MATLOCID_GUID16`),1,8) || '-' || substr(lower(`SCM_MATLOCID_GUID16`),9,4) || '-' || substr(lower(`SCM_MATLOCID_GUID16`),13,4) || '-' || substr(lower(`SCM_MATLOCID_GUID16`),17,4) || '-' || substr(lower(`SCM_MATLOCID_GUID16`),21) as `SCM_MATLOCID_GUID16`,
 	 	`SCM_MATLOCID_GUID22`,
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
		`MATNR`,
 	 	`BERID_TEXT`,
 	 	`BERID`,
 	 	`DISMM`,
 	 	CAST(`EISBE` AS DOUBLE) AS `EISBE`,
 	 	CAST(`MABST` AS DOUBLE) AS `MABST`,
 	 	CAST(`MINBE` AS DOUBLE) AS `MINBE`,
 	 	`WERKS`,
 	 	CAST(`BSTMA` AS DOUBLE) AS `BSTMA`,
 	 	`LOEKZ`,
 	 	`AUTRU`,
 	 	`PSTAT`,
 	 	`KZKFK`,
 	 	`SCM_MATLOCID_GUID16`,
 	 	`SCM_MATLOCID_GUID22`,
 	 	CAST(`DELFLAG` AS BOOLEAN) AS `DELFLAG`,
 	 	`CDCHANGENR`,
 	 	CAST(`PSL_INSDATE` AS TIMESTAMP) AS `PSL_INSDATE`,
 	 	CAST(`PSL_UPDDATE` AS TIMESTAMP) AS `PSL_UPDDATE`
	from transform_data
	)

	select * from type_data

