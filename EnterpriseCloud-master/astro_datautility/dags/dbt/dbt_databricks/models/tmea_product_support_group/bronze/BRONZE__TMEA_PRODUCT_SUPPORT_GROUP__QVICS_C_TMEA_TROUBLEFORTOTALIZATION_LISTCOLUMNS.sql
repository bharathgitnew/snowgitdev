{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='QVICS_C_TMEA_TROUBLEFORTOTALIZATION_LISTCOLUMNS'
        ,unique_key = ['']
        ,tags=["qvics"]
        ,transient=false
        ) }}

    with source_data as
    (
    SELECT
	try_variant_get(JSONFIELD, '$["id"]', 'STRING') AS id,
	try_variant_get(JSONFIELD, '$["labelName_J"]', 'STRING') AS labelName_J,
	try_variant_get(JSONFIELD, '$["labelName_E"]', 'STRING') AS labelName_E,
	try_variant_get(JSONFIELD, '$["columnName_J"]', 'STRING') AS columnName_J,
	try_variant_get(JSONFIELD, '$["columnName_E"]', 'STRING') AS columnName_E,
	try_variant_get(JSONFIELD, '$["isSelectable"]', 'STRING') AS isSelectable,
	try_variant_get(JSONFIELD, '$["isHidden"]', 'STRING') AS isHidden,
	try_variant_get(JSONFIELD, '$["width"]', 'NUMBER(38,0)') AS width,
	try_variant_get(JSONFIELD, '$["firstSortInDesc"]', 'STRING') AS firstSortInDesc,
	try_variant_get(JSONFIELD, '$["precedence"]', 'NUMBER(38,0)') AS precedence,
	_FILEDATE,
	_FILENAME
FROM {{ source('QVICS', 'TroubleForTotalization_ListColumns') }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source('QVICS', 'TroubleForTotalization_ListColumns') }})
    )
    ,transform_data as
    (
    SELECT
	'{{ invocation_id }}' AS _AUDIT_LOG_ID
,	 SHA2('hash_me', 256) AS _ROW_HASH
,	_FILEDATE
,	_FILENAME
,	id
,	labelName_J
,	labelName_E
,	columnName_J
,	columnName_E
,	isSelectable
,	isHidden
,	width
,	firstSortInDesc
,	precedence
FROM source_data
)
,type_data as (
    SELECT 
	CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID
,	CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH
,	CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE
,	CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME
,	id
,	labelName_J
,	labelName_E
,	columnName_J
,	columnName_E
,	isSelectable
,	isHidden
,	width
,	firstSortInDesc
,	precedence
 from transform_data 
)
SELECT * from type_data