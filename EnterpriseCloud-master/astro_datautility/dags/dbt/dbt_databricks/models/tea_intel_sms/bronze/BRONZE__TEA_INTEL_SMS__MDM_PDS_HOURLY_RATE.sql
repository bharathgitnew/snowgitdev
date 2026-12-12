/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-MDM\PDS_Hourly_Rate__MDM_PDS_Hourly_Rate.SQL 
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\mdm\PDS_Hourly_Rate.SQL 
-materialized incremental
-alias PDS_Hourly_Rate 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema MDM
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/17/2022 7:25:00 PM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='MDM_PDS_HOURLY_RATE',
    unique_key = ['Invoice_to_BPID']
) }}


with source_data as 
(
    SELECT 
        try_variant_get(JSONFIELD, '$["Invoice to BP"]', 'STRING') AS Invoice_to_BP, 
        try_variant_get(JSONFIELD, '$["Invoice to BPID"]', 'STRING') AS Invoice_to_BPID,	 
        try_variant_get(JSONFIELD, '$["Paid Service Hourly Rate"]', 'DECIMAL(38,9)') AS Paid_Service_Hourly_Rate,
    _FILEDATE,
    _FILENAME
FROM {{ source("MDM", "PDS_HOURLY_RATE") }} 
        WHERE _FileDate = (SELECT MAX(_FileDate) FROM {{ source("MDM", "PDS_HOURLY_RATE") }}) 
        )
,	transform_data as
(
    SELECT 
		'{{ invocation_id }}' AS _AUDIT_LOG_ID,
		SHA2('hash_me', 256) as _ROW_HASH,
		_FILEDATE,
		_FILENAME,
		source_data.INVOICE_TO_BPID AS Invoice_to_BPID,
		source_data.INVOICE_TO_BP AS Invoice_to_BP,
		source_data.PAID_SERVICE_HOURLY_RATE AS Paid_Service_Hourly_Rate
FROM source_data
        )
,	type_data as 
(
    select
		CAST(_AUDIT_LOG_ID as VARCHAR(128)) as _AUDIT_LOG_ID,
		cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
		cast(_FILEDATE as TIMESTAMP_NTZ) as _FILEDATE,
		cast(_FILENAME as VARCHAR(16777216)) as _FILENAME,
		cast(INVOICE_TO_BPID as VARCHAR(16777216)) as INVOICE_TO_BPID,
		cast(INVOICE_TO_BP as VARCHAR(16777216)) as INVOICE_TO_BP,
		cast(PAID_SERVICE_HOURLY_RATE as NUMBER(38,0)) as PAID_SERVICE_HOURLY_RATE
from transform_data
    )
select * from type_data