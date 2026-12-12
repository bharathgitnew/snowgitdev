/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='insert_overwrite',
    	  alias='UPS_ALL_PARTS_OUT_OF_SCOPE',
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILEDATE
        ,_FILENAME
		,try_variant_get(JSONFIELD, '$["BU"]', 'STRING') AS BU
        ,try_variant_get(JSONFIELD, '$["HS"]', 'STRING') AS HS
        ,try_variant_get(JSONFIELD, '$["HS Cod6 Digi"]', 'STRING') AS HS_COD6_DIGI
        ,try_variant_get(JSONFIELD, '$["HS Code2 Digi"]', 'STRING') AS HS_CODE2_DIGI
        ,try_variant_get(JSONFIELD, '$["Judgement flag"]', 'STRING') AS JUDGEMENT_FLAG
        ,try_variant_get(JSONFIELD, '$["Material"]', 'STRING') AS MATERIAL
        ,try_variant_get(JSONFIELD, '$["Material Memo"]', 'STRING') AS MATERIAL_MEMO
        ,try_variant_get(JSONFIELD, '$["P/N"]', 'STRING') AS P_N
        ,try_variant_get(JSONFIELD, '$["P/N2"]', 'STRING') AS P_N2
        ,try_variant_get(JSONFIELD, '$["US HS 10 Digi"]', 'STRING') AS US_HS_10_DIGI
        ,try_variant_get(JSONFIELD, '$["COO"]', 'STRING') AS COO
        ,try_variant_get(JSONFIELD, '$["US Priority"]', 'STRING') AS US_PRIORITY
    FROM {{ source('UPS','UPS_ALL_PARTS_OUT_OF_SCOPE') }}
	where _FILEDATE = (select max(_FILEDATE) from {{ source('UPS', 'UPS_ALL_PARTS_OUT_OF_SCOPE') }})


	),
	
	transform_data as (
    SELECT
        _FILEDATE AS _FILEDATE
        ,_FILENAME AS _FILENAME
        ,'{{ invocation_id }}' AS _AUDIT_LOG_ID
        ,SHA2('hash_me', 256) AS _ROW_HASH
		,BU
        ,HS
        ,HS_COD6_DIGI
        ,HS_CODE2_DIGI
        ,JUDGEMENT_FLAG
        ,MATERIAL
        ,MATERIAL_MEMO
        ,P_N
        ,P_N2
        ,US_HS_10_DIGI
        ,COO
        ,US_PRIORITY
    FROM source_data
),

type_data as (
    SELECT
        _FILEDATE
        ,_FILENAME
        ,_AUDIT_LOG_ID
        ,_ROW_HASH
		,BU
        ,HS
        ,HS_COD6_DIGI
        ,HS_CODE2_DIGI
        ,JUDGEMENT_FLAG
        ,MATERIAL
        ,MATERIAL_MEMO
        ,P_N
        ,P_N2
        ,US_HS_10_DIGI
        ,COO
        ,US_PRIORITY
    FROM transform_data 
)

	select * from type_data