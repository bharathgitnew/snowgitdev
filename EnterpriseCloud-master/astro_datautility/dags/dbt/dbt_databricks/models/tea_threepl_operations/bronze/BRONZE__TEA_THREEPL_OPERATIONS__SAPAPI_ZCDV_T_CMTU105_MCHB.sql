/************
	Model file generated from SAPAPIUtility 
	*************/

	
	{{ config(
    	  materialized='tel_incremental',
    	  incremental_strategy='merge',
    	  alias='SAPAPI_ZCDV_T_CMTU105_MCHB',
    	  unique_key = ['MATNR','WERKS','LGORT','CHARG'],
    	  transient=false	
) }} 

	with source_data as ( 
    SELECT
        _FILENAME,
        _FILEDATE,
		try_variant_get(JSONFIELD, '$["Mandt"]', 'STRING') AS MANDT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING') AS MATNR,
		try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING') AS WERKS,
		try_variant_get(JSONFIELD, '$["LGORT"]', 'STRING') AS LGORT,
		try_variant_get(JSONFIELD, '$["CHARG"]', 'STRING') AS CHARG,
		try_variant_get(JSONFIELD, '$["LVORM"]', 'STRING') AS LVORM,
		try_variant_get(JSONFIELD, '$["ERSDA"]', 'STRING') AS ERSDA,
		try_variant_get(JSONFIELD, '$["ERNAM"]', 'STRING') AS ERNAM,
		try_variant_get(JSONFIELD, '$["LAEDA"]', 'STRING') AS LAEDA,
		try_variant_get(JSONFIELD, '$["AENAM"]', 'STRING') AS AENAM,
		try_variant_get(JSONFIELD, '$["LFGJA"]', 'STRING') AS LFGJA,
		try_variant_get(JSONFIELD, '$["LFMON"]', 'STRING') AS LFMON,
		try_variant_get(JSONFIELD, '$["SPERC"]', 'STRING') AS SPERC,
		try_variant_get(JSONFIELD, '$["CLABS"]', 'STRING') AS CLABS,
		try_variant_get(JSONFIELD, '$["CUMLM"]', 'STRING') AS CUMLM,
		try_variant_get(JSONFIELD, '$["CINSM"]', 'STRING') AS CINSM,
		try_variant_get(JSONFIELD, '$["CEINM"]', 'STRING') AS CEINM,
		try_variant_get(JSONFIELD, '$["CSPEM"]', 'STRING') AS CSPEM,
		try_variant_get(JSONFIELD, '$["CRETM"]', 'STRING') AS CRETM,
		try_variant_get(JSONFIELD, '$["CVMLA"]', 'STRING') AS CVMLA,
		try_variant_get(JSONFIELD, '$["CVMUM"]', 'STRING') AS CVMUM,
		try_variant_get(JSONFIELD, '$["CVMIN"]', 'STRING') AS CVMIN,
		try_variant_get(JSONFIELD, '$["CVMEI"]', 'STRING') AS CVMEI,
		try_variant_get(JSONFIELD, '$["CVMSP"]', 'STRING') AS CVMSP,
		try_variant_get(JSONFIELD, '$["CVMRE"]', 'STRING') AS CVMRE,
		try_variant_get(JSONFIELD, '$["KZICL"]', 'STRING') AS KZICL,
		try_variant_get(JSONFIELD, '$["KZICQ"]', 'STRING') AS KZICQ,
		try_variant_get(JSONFIELD, '$["KZICE"]', 'STRING') AS KZICE,
		try_variant_get(JSONFIELD, '$["KZICS"]', 'STRING') AS KZICS,
		try_variant_get(JSONFIELD, '$["KZVCL"]', 'STRING') AS KZVCL,
		try_variant_get(JSONFIELD, '$["KZVCQ"]', 'STRING') AS KZVCQ,
		try_variant_get(JSONFIELD, '$["KZVCE"]', 'STRING') AS KZVCE,
		try_variant_get(JSONFIELD, '$["KZVCS"]', 'STRING') AS KZVCS,
		try_variant_get(JSONFIELD, '$["HERKL"]', 'STRING') AS HERKL,
		try_variant_get(JSONFIELD, '$["CHDLL"]', 'STRING') AS CHDLL,
		try_variant_get(JSONFIELD, '$["CHJIN"]', 'STRING') AS CHJIN,
		try_variant_get(JSONFIELD, '$["CHRUE"]', 'STRING') AS CHRUE,
		try_variant_get(JSONFIELD, '$["SgtScat"]', 'STRING') AS SGTSCAT, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["FshSeasonYear"]', 'STRING') AS FSHSEASONYEAR, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["FshSeason"]', 'STRING') AS FSHSEASON, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["FshCollection"]', 'STRING') AS FSHCOLLECTION, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["FshTheme"]', 'STRING') AS FSHTHEME, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["FshSallocQty"]', 'STRING') AS FSHSALLOCQTY, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Clabs"]', 'STRING') AS CWM_CLABS, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Cinsm"]', 'STRING') AS CWM_CINSM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Ceinm"]', 'STRING') AS CWM_CEINM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Cspem"]', 'STRING') AS CWM_CSPEM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Cretm"]', 'STRING') AS CWM_CRETM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Cumlm"]', 'STRING') AS CWM_CUMLM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Cvmla"]', 'STRING') AS CWM_CVMLA, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Cvmin"]', 'STRING') AS CWM_CVMIN, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Cvmei"]', 'STRING') AS CWM_CVMEI, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Cvmsp"]', 'STRING') AS CWM_CVMSP, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Cvmre"]', 'STRING') AS CWM_CVMRE, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["Cwm_Cvmum"]', 'STRING') AS CWM_CVMUM, -- No Mapping in GMX
		try_variant_get(JSONFIELD, '$["update_date"]', 'STRING') AS UPDATE_DATE -- No Mapping in GMX
from {{ source('SAPH','SAP_US_MMT_EV_MCHB') }}
	{% if is_tel_incremental() %}
		WHERE  _FILEDATE >= IFNULL((SELECT MAX(_FILEDATE) FROM {{ this }}),'1970-01-01')
	{% endif %}
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY try_variant_get(JSONFIELD, '$["MATNR"]', 'STRING'),try_variant_get(JSONFIELD, '$["WERKS"]', 'STRING'),try_variant_get(JSONFIELD, '$["LGORT"]', 'STRING'),try_variant_get(JSONFIELD, '$["CHARG"]', 'STRING')  ORDER BY _FILEDATE DESC )) = 1

	),
	
	transform_data as (
    SELECT
        _FILENAME AS _FILENAME,
        _FILEDATE AS _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
		MATNR as MATNR,
		WERKS as WERKS,
		LGORT as LGORT,
		CHARG as CHARG,
		Case when `LVORM`='X' then 'true' else 'false' end as `LVORM`,
		COALESCE(REGEXP_REPLACE(try_to_date(`ERSDA`),'-',''),'') as `ERSDA`,
		ERNAM as ERNAM,
		LPAD(coalesce(`LAEDA`,'', 0),8,'0') as `LAEDA`,
		coalesce(`AENAM`,'', 0) as `AENAM`,
		coalesce(`LFGJA`,'', 0) as `LFGJA`,
		LPAD(coalesce(`LFMON`,'', 0),2,'0') as `LFMON`,
		coalesce(`SPERC`,'', 0) as `SPERC`,
		CLABS as CLABS,
		coalesce(`CUMLM`,'', 0) as `CUMLM`,
		coalesce(`CINSM`,'', 0) as `CINSM`,
		CEINM as CEINM,
		CSPEM as CSPEM,
		CRETM as CRETM,
		CVMLA as CVMLA,
		CVMUM as CVMUM,
		CVMIN as CVMIN,
		CVMEI as CVMEI,
		CVMSP as CVMSP,
		CVMRE as CVMRE,
		coalesce(`KZICL`,'', 0) as `KZICL`,
		coalesce(`KZICQ`,'', 0) as `KZICQ`,
		coalesce(`KZICE`,'', 0) as `KZICE`,
		coalesce(`KZICS`,'', 0) as `KZICS`,
		coalesce(`KZVCL`,'', 0) as `KZVCL`,
		coalesce(`KZVCQ`,'', 0) as `KZVCQ`,
		coalesce(`KZVCE`,'', 0) as `KZVCE`,
		coalesce(`KZVCS`,'', 0) as `KZVCS`,
		coalesce(`HERKL`,'', 0) as `HERKL`,
		COALESCE(REGEXP_REPLACE(try_to_date(`CHDLL`),'-',''),'') as `CHDLL`,
		CHJIN as CHJIN,
		CHRUE as CHRUE,
		SGTSCAT as SGTSCAT,
		FSHSEASONYEAR as FSHSEASONYEAR,
		FSHSEASON as FSHSEASON,
		FSHCOLLECTION as FSHCOLLECTION,
		FSHTHEME as FSHTHEME,
		FSHSALLOCQTY as FSHSALLOCQTY,
		CWM_CLABS as CWM_CLABS,
		CWM_CINSM as CWM_CINSM,
		CWM_CEINM as CWM_CEINM,
		CWM_CSPEM as CWM_CSPEM,
		CWM_CRETM as CWM_CRETM,
		CWM_CUMLM as CWM_CUMLM,
		CWM_CVMLA as CWM_CVMLA,
		CWM_CVMIN as CWM_CVMIN,
		CWM_CVMEI as CWM_CVMEI,
		CWM_CVMSP as CWM_CVMSP,
		CWM_CVMRE as CWM_CVMRE,
		CWM_CVMUM as CWM_CVMUM,
		UPDATE_DATE as UPDATE_DATE
    FROM source_data 
),

type_data as (
    SELECT
		CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        CAST(_AUDIT_LOG_ID as VARCHAR(128)) as _AUDIT_LOG_ID,
        CAST(_ROW_HASH as VARCHAR(128)) as _ROW_HASH,
		MATNR,
		WERKS,
		LGORT,
		CHARG,
		LVORM,
		ERSDA,
		ERNAM,
		LAEDA,
		AENAM,
		LFGJA,
		LFMON,
		SPERC,
		CLABS,
		CUMLM,
		CINSM,
		CEINM,
		CSPEM,
		CRETM,
		CVMLA,
		CVMUM,
		CVMIN,
		CVMEI,
		CVMSP,
		CVMRE,
		KZICL,
		KZICQ,
		KZICE,
		KZICS,
		KZVCL,
		KZVCQ,
		KZVCE,
		KZVCS,
		HERKL,
		CHDLL,
		CHJIN,
		CHRUE,
		SGTSCAT,
		FSHSEASONYEAR,
		FSHSEASON,
		FSHCOLLECTION,
		FSHTHEME,
		FSHSALLOCQTY,
		CWM_CLABS,
		CWM_CINSM,
		CWM_CEINM,
		CWM_CSPEM,
		CWM_CRETM,
		CWM_CUMLM,
		CWM_CVMLA,
		CWM_CVMIN,
		CWM_CVMEI,
		CWM_CVMSP,
		CWM_CVMRE,
		CWM_CVMUM,
		UPDATE_DATE
    FROM transform_data 
)

	select * from type_data