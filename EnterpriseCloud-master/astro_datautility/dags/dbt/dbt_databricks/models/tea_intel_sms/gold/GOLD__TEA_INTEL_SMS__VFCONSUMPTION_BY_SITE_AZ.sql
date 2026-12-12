{{ config(
        alias = 'VFCONSUMPTION_BY_SITE_AZ',
        materialized='tel_incremental',
        incremental_strategy = 'insert_overwrite',
        transient = false,
    	tags=['MSBI']
) }}

WITH vfbom_org
AS (
	SELECT 
		FILEDATE,
		process,
		CONSOLIDATED_SPN,
		OEM_SPN,
		ALTERNATE_REPAIRED_SPN,
		INTEL_PART_NUMBER,
		ITEM_DESCRIPTION,
		INVENTORYCATEGORY1,
		Machine_Type,
		MSQLOW,
		MSQHIGH
	FROM {{ ref('BRONZE__TEA_INTEL_SMS__FILE_INTEL_VFBOM') }}
	WHERE process ilike '1274'
	),
vfbom
AS (
	SELECT DISTINCT 
		FILEDATE,
		substr(process, 0, 4) AS process,
		CONSOLIDATED_SPN,
		OEM_SPN,
		ALTERNATE_REPAIRED_SPN,
		INTEL_PART_NUMBER,
		ITEM_DESCRIPTION,
		INVENTORYCATEGORY1,
		MSQLOW,
		MSQHIGH
	FROM vfbom_org
	),
demand
AS (
	SELECT item AS MATDOC_MATERIAL_NUMBER,
		CONCAT (
			year(PERIOD),
			LPAD(month(PERIOD), 2, '0')
			) AS YEARMONTH,
		SOLD_TO_BP AS SOLD_TO_BP_CODE,
		REGION,
		DATEDIFF(month, PERIOD, CURRENT_DATE - 1) AS MOU_month,
		sum(SO_QTY) AS QTY
	FROM {{ ref('SILVER__TEA_INTEL_SMS__DEMAND_BY_SITE_V2') }}
	WHERE PERIOD >= DATEADD(month, - 35, CURRENT_DATE - 1)
	GROUP BY MATDOC_MATERIAL_NUMBER,
		YEARMONTH,
		PERIOD,
		SOLD_TO_BP,
		REGION
	),
M12_sum
AS (
	SELECT MATDOC_MATERIAL_NUMBER,
		MOU_month,
		SUM(QTY) AS qty
	FROM demand
	WHERE (
			SOLD_TO_BP_CODE IN (
				'Intel-INT42',
				'Intel-INT32',
				'Intel-INT12C',
				'Intel-INT11',
				'Intel-INT12'
				)
			OR REGION = 'AZ'
			)
		AND YEARMONTH >= CONCAT (
			year(ADD_MONTHS(DATEADD(day, - 1, CURRENT_DATE), - 11)),
			LPAD(month(ADD_MONTHS(DATEADD(day, - 1, CURRENT_DATE), - 11)), 2, '0')
			)
	GROUP BY MATDOC_MATERIAL_NUMBER,
		MOU_month
	),
monthwise_count
AS (
	SELECT MATDOC_MATERIAL_NUMBER,
		CASE 
			WHEN month.MOU_month = '11'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M12,
		CASE 
			WHEN month.MOU_month = '10'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M11,
		CASE 
			WHEN month.MOU_month = '9'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M10,
		CASE 
			WHEN month.MOU_month = '8'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M9,
		CASE 
			WHEN month.MOU_month = '7'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M8,
		CASE 
			WHEN month.MOU_month = '6'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M7,
		CASE 
			WHEN month.MOU_month = '5'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M6,
		CASE 
			WHEN month.MOU_month = '4'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M5,
		CASE 
			WHEN month.MOU_month = '3'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M4,
		CASE 
			WHEN month.MOU_month = '2'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M3,
		CASE 
			WHEN month.MOU_month = '1'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M2,
		CASE 
			WHEN month.MOU_month = '0'
				THEN coalesce(month.qTY, 0)
			ELSE 0
			END AS M1
	FROM M12_sum AS month
	),
monthwise_sum
AS (
	SELECT MATDOC_MATERIAL_NUMBER,
		sum(m12) AS m12,
		sum(m11) AS m11,
		sum(m10) AS m10,
		sum(m9) AS m9,
		sum(m8) AS m8,
		sum(m7) AS m7,
		sum(m6) AS m6,
		sum(m5) AS m5,
		sum(m4) AS m4,
		sum(m3) AS m3,
		sum(m2) AS m2,
		sum(m1) AS m1
	FROM monthwise_count
	GROUP BY MATDOC_MATERIAL_NUMBER
	),
source_data
AS (
	SELECT vfbom.FILEDATE,
		vfbom.process,
		vfbom.CONSOLIDATED_SPN,
		vfbom.OEM_SPN,
		vfbom.ALTERNATE_REPAIRED_SPN,
		vfbom.INTEL_PART_NUMBER,
		vfbom.ITEM_DESCRIPTION,
		vfbom.MSQLOW,
		vfbom.MSQHIGH,
		'AZ' AS SITE,
		coalesce(Month.M12, 0) AS M12,
		coalesce(Month.M11, 0) AS m11,
		coalesce(Month.M10, 0) AS m10,
		coalesce(Month.M9, 0) AS m9,
		coalesce(Month.M8, 0) AS m8,
		coalesce(Month.M7, 0) AS m7,
		coalesce(Month.M6, 0) AS m6,
		coalesce(Month.M5, 0) AS m5,
		coalesce(Month.M4, 0) AS m4,
		coalesce(Month.M3, 0) AS m3,
		coalesce(Month.M2, 0) AS m2,
		coalesce(Month.M1, 0) AS m1
	FROM vfbom AS vfbom
	LEFT JOIN monthwise_sum AS month ON month.MATDOC_MATERIAL_NUMBER = VFBOM.CONSOLIDATED_SPN
	),
transform_data as (
SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID,
	SHA2('hash_me', 256) as _ROW_HASH,
	FILEDATE,
	process,
	CONSOLIDATED_SPN,
	OEM_SPN,
	ALTERNATE_REPAIRED_SPN,
	INTEL_PART_NUMBER,
	ITEM_DESCRIPTION,
	MSQLOW,
	MSQHIGH,
	SITE,
    coalesce(M12, 0) as M12, 
    coalesce(M11, 0) as M11, 
    coalesce(M10, 0) as M10, 
    coalesce(M9, 0) as M9, 
    coalesce(M8, 0) as M8, 
    coalesce(M7, 0) as M7, 
    coalesce(M6, 0) as M6, 
    coalesce(M5, 0) as M5, 
    coalesce(M4, 0) as M4, 
    coalesce(M3, 0) as M3, 
    coalesce(M2, 0) as M2, 
    coalesce(M1, 0) as M1,
 from source_data
),

type_data as (
SELECT
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
	FILEDATE,
	PROCESS,
	CONSOLIDATED_SPN,
	OEM_SPN,
	ALTERNATE_REPAIRED_SPN,
	INTEL_PART_NUMBER,
	ITEM_DESCRIPTION,
	CAST(MSQLOW AS NUMBER(38,0)) AS MSQLOW,
	CAST(MSQHIGH AS NUMBER(38,0)) AS MSQHIGH,
	CAST(SITE AS VARCHAR(2)) AS SITE,
	CAST(M12 AS DOUBLE) AS M12,
	CAST(M11 AS DOUBLE) AS M11,
	CAST(M10 AS DOUBLE) AS M10,
	CAST(M9 AS DOUBLE) AS M9,
	CAST(M8 AS DOUBLE) AS M8,
	CAST(M7 AS DOUBLE) AS M7,
	CAST(M6 AS DOUBLE) AS M6,
	CAST(M5 AS DOUBLE) AS M5,
	CAST(M4 AS DOUBLE) AS M4,
	CAST(M3 AS DOUBLE) AS M3,
	CAST(M2 AS DOUBLE) AS M2,
	CAST(M1 AS DOUBLE) AS M1
 from transform_data
)

Select * from type_data