{{ config(
    materialized='incremental',
    incremental_strategy='insert_overwrite',
    alias='Capital_PO_Change_Log',
    unique_key = []
) }}

-- Full Refresh is Records from Latest File
-- Incremental is Records from Latest File

with source_data as
(
    SELECT
        	_FILENAME
        	,_FILEDATE
        	,try_variant_get(JSONFIELD, '$["PO_NUMBER"]', 'STRING') AS PO_NUMBER
        	,try_variant_get(JSONFIELD, '$["LINE_NUMBER"]', 'STRING') AS LINE_NUMBER
        	,try_variant_get(JSONFIELD, '$["REV"]', 'DECIMAL(38,9)') AS REV
        	,try_variant_get(JSONFIELD, '$["CHANGE_TYPE_ID"]', 'DECIMAL(38,9)') AS CHANGE_TYPE_ID
        	,try_variant_get(JSONFIELD, '$["OLD_VALUE"]', 'STRING') AS OLD_VALUE
        	,try_variant_get(JSONFIELD, '$["NEW_VALUE"]', 'STRING') AS NEW_VALUE
        FROM {{ source("TELCUSTOMER", "CAPITAL_PO_CHANGE_LOG") }}
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("TELCUSTOMER", "CAPITAL_PO_CHANGE_LOG") }})
)
,transform_data as
(
    SELECT
        source_data.PO_NUMBER,
        source_data.LINE_NUMBER,
        source_data.REV,
        source_data.CHANGE_TYPE_ID,
        source_data.OLD_VALUE,
        source_data.NEW_VALUE
        ,'{{ invocation_id }}' AS AUDIT_LOG_ID
        FROM source_data
)
,type_data as 
(
    select
        cast(PO_NUMBER as VARCHAR(16777216)) as PO_NUMBER,
        cast(LINE_NUMBER as VARCHAR(16777216)) as LINE_NUMBER,
        cast(REV as NUMBER(38,0)) as REV,
        cast(CHANGE_TYPE_ID as NUMBER(38,0)) as CHANGE_TYPE_ID,
        cast(OLD_VALUE as VARCHAR(16777216)) as OLD_VALUE,
        cast(NEW_VALUE as VARCHAR(16777216)) as NEW_VALUE,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID
    from transform_data
    )
select * from type_data