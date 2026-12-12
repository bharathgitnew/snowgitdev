/**********************************
File built from dbtConvert.ps1
parameters:
-filename C:\Source\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-Sirfis\sirfis_forecast.SQL
-newFile C:\Source\Repos\EnterpriseCloud\dbt\lz_to_ods\models\sirfis\Sirfis_Forecast.SQL
-materialized incremental
-alias Sirfis_Forecast
-incremental_strategy merge
-envVariable <<LZ>>
-sourceSchema sirfis
-sourceDatabase LZ_DEV
-useDistinct $false
model file generated on: 1/10/2022 11:04:06 AM
***********************************/
{{ config(
     materialized='tel_incremental',
    incremental_strategy='merge',
    unique_key=['_APPENDEDDATE'],
    alias='SIRFIS_PARTS_SIRFIS_FORECAST_BASE'
) }}


with source_data as
(
    SELECT
         _Filename
        ,_Filedate
        ,try_variant_get(JSONFIELD, '$["forecastId"]', 'INT') AS Id
        ,try_variant_get(JSONFIELD, '$["ueid"]', 'INT') AS ueid
        ,try_variant_get(JSONFIELD, '$["supplierCsiChildCount"]', 'INT') AS supplierCsiChildCount
        ,try_variant_get(JSONFIELD, '$["childCsiGaps"]', 'INT') AS childCsiGaps
        ,try_variant_get(JSONFIELD, '$["stateCode"]', 'STRING') AS stateCode
        ,try_variant_get(JSONFIELD, '$["statusCode"]', 'STRING') AS statusCode
        ,try_variant_get(JSONFIELD, '$["category"]', 'STRING') AS category
        ,try_variant_get(JSONFIELD, '$["model"]', 'STRING') AS model
        ,try_variant_get(JSONFIELD, '$["ceid"]', 'STRING') AS ceid
        ,try_variant_get(JSONFIELD, '$["entityCode"]', 'STRING') AS entityCode
        ,try_variant_get(JSONFIELD, '$["capacityProcess"]', 'STRING') AS capacityProcess
        ,try_variant_get(JSONFIELD, '$["site"]', 'STRING') AS site
        ,try_variant_get(JSONFIELD, '$["description"]', 'STRING') AS description
        ,try_variant_get(JSONFIELD, '$["supplierNumber"]', 'STRING') AS supplierNumber
        ,try_variant_get(JSONFIELD, '$["supplierName"]', 'STRING') AS supplierName
        ,try_variant_get(JSONFIELD, '$["transitMode"]', 'STRING') AS transitMode
        ,try_variant_get(JSONFIELD, '$["transitOrigin"]', 'STRING') AS transitOrigin
        ,try_variant_get(JSONFIELD, '$["transitTime"]', 'INT') AS transitTime
        ,try_variant_get(JSONFIELD, '$["parentForecastId"]', 'INT') AS parentForecastId
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["rdd"]', 'STRING'),'/Date()/')) AS rdd
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["ctd"]', 'STRING'),'/Date()/')) AS ctd
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["rtd"]', 'STRING'),'/Date()/')) AS rtd
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["responseStd"]', 'STRING'),'/Date()/')) AS responseStd
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["std"]', 'STRING'),'/Date()/')) AS std
        ,try_variant_get(JSONFIELD, '$["supplierMap"]', 'STRING') AS supplierMap
        ,try_variant_get(JSONFIELD, '$["reuseCapacityProcess"]', 'STRING') AS reuseCapacityProcess
        ,try_variant_get(JSONFIELD, '$["reuseEntityCode"]', 'STRING') AS reuseEntityCode
        ,try_variant_get(JSONFIELD, '$["reuseCeid"]', 'STRING') AS reuseCeid
        ,try_variant_get(JSONFIELD, '$["reuseSite"]', 'STRING') AS reuseSite
        ,try_variant_get(JSONFIELD, '$["hand"]', 'STRING') AS hand
        ,try_variant_get(JSONFIELD, '$["impact"]', 'STRING') AS impact
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["releaseDate"]', 'STRING'),'/Date()/')) AS releaseDate
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["responseDate"]', 'STRING'),'/Date()/')) AS responseDate
        ,try_variant_get(JSONFIELD, '$["poNumber"]', 'STRING') AS poNumber
        ,try_variant_get(JSONFIELD, '$["poLineNumber"]', 'STRING') AS poLineNumber
        ,try_variant_get(JSONFIELD, '$["quantity"]', 'DECIMAL') AS quantity
        ,try_variant_get(JSONFIELD, '$["buildTime"]', 'STRING') AS buildTime
        ,try_variant_get(JSONFIELD, '$["conversionLocation"]', 'STRING') AS conversionLocation
        ,try_variant_get(JSONFIELD, '$["action"]', 'STRING') AS action
        ,try_variant_get(JSONFIELD, '$["serialNumber"]', 'STRING') AS serialNumber
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["actionDate"]', 'STRING'),'/Date()/')) AS actionDate
        ,try_variant_get(JSONFIELD, '$["campus"]', 'STRING') AS campus
        ,try_variant_get(JSONFIELD, '$["cpid"]', 'INT') AS cpid
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["createdDate"]', 'STRING'),'/Date()/')) AS createdDate
        ,try_variant_get(JSONFIELD, '$["csiFulfillment"]', 'BOOLEAN') AS csiFulfillment
        ,try_variant_get(JSONFIELD, '$["csiType"]', 'STRING') AS csiType
        ,try_variant_get(JSONFIELD, '$["draft"]', 'STRING') AS draft
        ,try_variant_get(JSONFIELD, '$["isCsiLine"]', 'BOOLEAN') AS isCsiLine
        ,try_variant_get(JSONFIELD, '$["maxCsiGap"]', 'INT') AS maxCsiGap
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["maxCsiStd"]', 'STRING'),'/Date()/')) AS maxCsiStd
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["minCsiRtd"]', 'STRING'),'/Date()/')) AS minCsiRtd
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["modifiedDate"]', 'STRING'),'/Date()/')) AS modifiedDate
        ,try_variant_get(JSONFIELD, '$["pid"]', 'INT') AS pid
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["poDeliveryDate"]', 'STRING'),'/Date()/')) AS poDeliveryDate
        ,try_variant_get(JSONFIELD, '$["poReleaseIndicator"]', 'STRING') AS poReleaseIndicator
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["previousSdd"]', 'STRING'),'/Date()/')) AS previousSdd
        ,try_variant_get(JSONFIELD, '$["releaseUserId"]', 'INT') AS releaseUserId
        ,try_variant_get(JSONFIELD, '$["releaseUserName"]', 'STRING') AS releaseUserName
        ,try_variant_get(JSONFIELD, '$["responseComment"]', 'STRING') AS responseComment
        ,try_variant_get(JSONFIELD, '$["responseGapReason"]', 'STRING') AS responseGapReason
        ,try_variant_get(JSONFIELD, '$["responsePullInProbability"]', 'STRING') AS responsePullInProbability
        ,try_variant_get(JSONFIELD, '$["responseStdConditional"]', 'BOOLEAN') AS responseStdConditional
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["responseNextUpdate"]', 'STRING'),'/Date()/')) AS responseNextUpdate
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["responseSupplierConversionRdd"]', 'STRING'),'/Date()/')) AS responseSupplierConversionRdd
        ,try_variant_get(JSONFIELD, '$["responseUserId"]', 'INT') AS responseUserId
        ,try_variant_get(JSONFIELD, '$["responseUserName"]', 'STRING') AS responseUserName
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["sdd"]', 'STRING'),'/Date()/')) AS sdd
        ,try_variant_get(JSONFIELD, '$["stdConditional"]', 'BOOLEAN') AS stdConditional
        ,try_variant_get(JSONFIELD, '$["storageLocation"]', 'STRING') AS storageLocation
        ,try_variant_get(JSONFIELD, '$["supplierComment"]', 'STRING') AS supplierComment
        ,TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["supplierConversionRdd"]', 'STRING'),'/Date()/')) AS supplierConversionRdd
        ,try_variant_get(JSONFIELD, '$["prefacStart"]', 'TIMESTAMP_NTZ') AS PrefacStart
        ,try_variant_get(JSONFIELD, '$["setStart"]', 'TIMESTAMP_NTZ') AS SetStart
        ,try_variant_get(JSONFIELD, '$["convertStart"]', 'TIMESTAMP_NTZ') AS ConvertStart
        
        ,try_variant_get(JSONFIELD, '$["requestCancellationFee"]', 'STRING') AS requestCancellationFee
        ,try_variant_get(JSONFIELD, '$["responseCurrentCancellationFee"]', 'STRING') AS responseCurrentCancellationFee
        ,try_variant_get(JSONFIELD, '$["responseHasNextCancellationFee"]', 'STRING') AS responseHasNextCancellationFee
        ,try_variant_get(JSONFIELD, '$["responseIsPartOfNegotiation"]', 'STRING') AS responseIsPartOfNegotiation
        
        ,to_date(regexp_extract(_Filename,'\\d++++\\D+\\d++\\D+\\d++'),'yyyy-MM-dd') as _AppendedDate
        ,row_number() over(partition by Id order by _filename desc) as Revision_Desc_Order
    FROM 
    {{ source("SIRFIS", "PARTS_SIRFIS_FORECAST") }}
    {% if is_tel_incremental() %}WHERE  _AppendedDate > IFNULL((SELECT MAX(_AppendedDate) FROM {{ this }}),'1970-01-01'){% endif %}

)

,transform_data as
(
    SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID
        ,SHA2('hash_me', 256) AS _ROW_HASH
        ,source_data._FILENAME AS _FILENAME
        ,source_data._FILEDATE AS _FILEDATE 
        ,source_data.ID AS ID
        ,source_data.UEID AS UEID
        ,source_data.SUPPLIERCSICHILDCOUNT AS SUPPLIERCSICHILDCOUNT
        ,source_data.CHILDCSIGAPS AS CHILDCSIGAPS
        ,source_data.STATECODE AS STATECODE
        ,source_data.STATUSCODE AS STATUSCODE
        ,source_data.CATEGORY AS CATEGORY
        ,source_data.MODEL AS MODEL
        ,source_data.CEID AS CEID
        ,source_data.ENTITYCODE AS ENTITYCODE
        ,source_data.CAPACITYPROCESS AS CAPACITYPROCESS
        ,source_data.SITE AS SITE
        ,source_data.DESCRIPTION AS DESCRIPTION
        ,source_data.SUPPLIERNUMBER AS SUPPLIERNUMBER
        ,source_data.SUPPLIERNAME AS SUPPLIERNAME
        ,source_data.TRANSITMODE AS TRANSITMODE
        ,source_data.TRANSITORIGIN AS TRANSITORIGIN
        ,source_data.TRANSITTIME AS TRANSITTIME
        ,source_data.PARENTFORECASTID AS PARENTFORECASTID
        ,source_data.RDD AS RDD
        ,source_data.CTD AS CTD
        ,source_data.RTD AS RTD
        ,source_data.RESPONSESTD AS RESPONSESTD
        ,source_data.STD AS STD
        ,source_data.SUPPLIERMAP AS SUPPLIERMAP
        ,source_data.REUSECAPACITYPROCESS AS REUSECAPACITYPROCESS
        ,source_data.REUSEENTITYCODE AS REUSEENTITYCODE
        ,source_data.REUSECEID AS REUSECEID
        ,source_data.REUSESITE AS REUSESITE
        ,source_data.HAND AS HAND
        ,source_data.IMPACT AS IMPACT
        ,source_data.RELEASEDATE AS RELEASEDATE
        ,source_data.RESPONSEDATE AS RESPONSEDATE
        ,source_data.PONUMBER AS PONUMBER
        ,source_data.POLINENUMBER AS POLINENUMBER
        ,source_data.QUANTITY AS QUANTITY
        ,source_data.BUILDTIME AS BUILDTIME
        ,source_data.CONVERSIONLOCATION AS CONVERSIONLOCATION
        ,source_data.ACTION AS ACTION
        ,source_data.SERIALNUMBER AS SERIALNUMBER
        ,source_data.ACTIONDATE AS ACTIONDATE
        ,source_data.CAMPUS AS CAMPUS
        ,source_data.CPID AS CPID
        ,source_data.CREATEDDATE AS CREATEDDATE
        ,source_data.CSIFULFILLMENT AS CSIFULFILLMENT
        ,source_data.CSITYPE AS CSITYPE
        ,source_data.DRAFT AS DRAFT
        ,source_data.ISCSILINE AS ISCSILINE
        ,source_data.MAXCSIGAP AS MAXCSIGAP
        ,source_data.MAXCSISTD AS MAXCSISTD
        ,source_data.MINCSIRTD AS MINCSIRTD
        ,source_data.MODIFIEDDATE AS MODIFIEDDATE
        ,source_data.PID AS PID
        ,source_data.PODELIVERYDATE AS PODELIVERYDATE
        ,source_data.PORELEASEINDICATOR AS PORELEASEINDICATOR
        ,source_data.PREVIOUSSDD AS PREVIOUSSDD
        ,source_data.RELEASEUSERID AS RELEASEUSERID
        ,source_data.RELEASEUSERNAME AS RELEASEUSERNAME
        ,source_data.RESPONSECOMMENT AS RESPONSECOMMENT
        ,source_data.RESPONSEGAPREASON AS RESPONSEGAPREASON
        ,source_data.RESPONSEPULLINPROBABILITY AS RESPONSEPULLINPROBABILITY
        ,source_data.RESPONSESTDCONDITIONAL AS RESPONSESTDCONDITIONAL
        ,source_data.RESPONSENEXTUPDATE AS RESPONSENEXTUPDATE
        ,source_data.RESPONSESUPPLIERCONVERSIONRDD AS RESPONSESUPPLIERCONVERSIONRDD
        ,source_data.RESPONSEUSERID AS RESPONSEUSERID
        ,source_data.RESPONSEUSERNAME AS RESPONSEUSERNAME
        ,source_data.SDD AS SDD
        ,source_data.STDCONDITIONAL AS STDCONDITIONAL
        ,source_data.STORAGELOCATION AS STORAGELOCATION
        ,source_data.SUPPLIERCOMMENT AS SUPPLIERCOMMENT
        ,source_data.SUPPLIERCONVERSIONRDD AS SUPPLIERCONVERSIONRDD
        ,source_data.PREFACSTART AS PrefacStart
        ,source_data.SETSTART AS SetStart
        ,source_data.CONVERTSTART AS ConvertStart        
        ,source_data.requestCancellationFee AS requestCancellationFee
        ,source_data.responseCurrentCancellationFee AS responseCurrentCancellationFee
        ,source_data.responseHasNextCancellationFee AS responseHasNextCancellationFee
        ,source_data.responseIsPartOfNegotiation responseIsPartOfNegotiation
        ,source_data._AppendedDate
        ,source_data.Revision_Desc_Order
    FROM source_data
)
,type_data as 
(
    select
        CAST(_AUDIT_LOG_ID AS VARCHAR(128)) AS _AUDIT_LOG_ID,
        CAST(_ROW_HASH AS VARCHAR(128)) AS _ROW_HASH,
        _FILENAME,
        cast(_FILEDATE as TIMESTAMP_NTZ) as _FILEDATE,
        cast(ID as NUMBER(38,0)) as ID,
        cast(UEID as NUMBER(38,0)) as UEID,
        cast(SUPPLIERCSICHILDCOUNT as NUMBER(38,0)) as SUPPLIERCSICHILDCOUNT,
        cast(CHILDCSIGAPS as NUMBER(38,0)) as CHILDCSIGAPS,
        STATECODE,
        STATUSCODE,
        CATEGORY,
        MODEL,
        CEID,
        ENTITYCODE,
        CAPACITYPROCESS,
        SITE,
        DESCRIPTION,
        SUPPLIERNUMBER,
        SUPPLIERNAME,
        TRANSITMODE,
        TRANSITORIGIN,
        cast(TRANSITTIME as NUMBER(38,0)) as TRANSITTIME,
        cast(PARENTFORECASTID as NUMBER(38,0)) as PARENTFORECASTID,
        cast(RDD as TIMESTAMP_NTZ) as RDD,
        cast(CTD as TIMESTAMP_NTZ) as CTD,
        cast(RTD as TIMESTAMP_NTZ) as RTD,
        cast(RESPONSESTD as TIMESTAMP_NTZ) as RESPONSESTD,
        cast(STD as TIMESTAMP_NTZ) as STD,
        SUPPLIERMAP,
        REUSECAPACITYPROCESS,
        REUSEENTITYCODE,
        REUSECEID,
        REUSESITE,
        HAND,
        IMPACT,
        cast(RELEASEDATE as TIMESTAMP_NTZ) as RELEASEDATE,
        cast(RESPONSEDATE as TIMESTAMP_NTZ) as RESPONSEDATE,
        PONUMBER,
        POLINENUMBER,
        cast(QUANTITY as NUMBER(38,0)) as QUANTITY,
        BUILDTIME,
        CONVERSIONLOCATION,
        ACTION,
        SERIALNUMBER,
        cast(ACTIONDATE as TIMESTAMP_NTZ) as ACTIONDATE,
        CAMPUS,
        cast(CPID as NUMBER(38,0)) as CPID,
        cast(CREATEDDATE as TIMESTAMP_NTZ) as CREATEDDATE,
        CSIFULFILLMENT,
        CSITYPE,
        DRAFT,
        ISCSILINE,
        cast(MAXCSIGAP as NUMBER(38,0)) as MAXCSIGAP,
        cast(MAXCSISTD as TIMESTAMP_NTZ) as MAXCSISTD,
        cast(MINCSIRTD as TIMESTAMP_NTZ) as MINCSIRTD,
        cast(MODIFIEDDATE as TIMESTAMP_NTZ) as MODIFIEDDATE,
        cast(PID as NUMBER(38,0)) as PID,
        cast(PODELIVERYDATE as TIMESTAMP_NTZ) as PODELIVERYDATE,
        PORELEASEINDICATOR,
        cast(PREVIOUSSDD as TIMESTAMP_NTZ) as PREVIOUSSDD,
        cast(RELEASEUSERID as NUMBER(38,0)) as RELEASEUSERID,
        RELEASEUSERNAME,
        RESPONSECOMMENT,
        RESPONSEGAPREASON,
        RESPONSEPULLINPROBABILITY,
        RESPONSESTDCONDITIONAL,
        cast(RESPONSENEXTUPDATE as TIMESTAMP_NTZ) as RESPONSENEXTUPDATE,
        cast(RESPONSESUPPLIERCONVERSIONRDD as TIMESTAMP_NTZ) as RESPONSESUPPLIERCONVERSIONRDD,
        cast(RESPONSEUSERID as NUMBER(38,0)) as RESPONSEUSERID,
        RESPONSEUSERNAME,
        cast(SDD as TIMESTAMP_NTZ) as SDD,
        STDCONDITIONAL,
        STORAGELOCATION,
        SUPPLIERCOMMENT,
        cast(SUPPLIERCONVERSIONRDD as TIMESTAMP_NTZ) as SUPPLIERCONVERSIONRDD,
        cast(PREFACSTART as TIMESTAMP_NTZ) as PREFACSTART,
        cast(SETSTART as TIMESTAMP_NTZ) as SETSTART,
        cast(CONVERTSTART as TIMESTAMP_NTZ) as CONVERTSTART

        ,CASE 
            WHEN UPPER(requestCancellationFee) = 'NULL' THEN NULL
            WHEN UPPER(requestCancellationFee) = 'TRUE' THEN TRUE
            WHEN UPPER(requestCancellationFee) = 'FALSE' THEN FALSE
            ELSE requestCancellationFee
        END AS requestCancellationFee

        ,responseCurrentCancellationFee::NUMBER(38,0) as responseCurrentCancellationFee
        
        , CASE 
            WHEN UPPER(responseHasNextCancellationFee) = 'NULL' THEN NULL
            WHEN UPPER(responseHasNextCancellationFee) = 'TRUE' THEN TRUE
            WHEN UPPER(responseHasNextCancellationFee) = 'FALSE' THEN FALSE
            ELSE responseHasNextCancellationFee
        END AS responseHasNextCancellationFee
        
        ,CASE 
            WHEN UPPER(responseIsPartOfNegotiation) = 'NULL' THEN NULL
            WHEN UPPER(responseIsPartOfNegotiation) = 'TRUE' THEN TRUE
            WHEN UPPER(responseIsPartOfNegotiation) = 'FALSE' THEN FALSE
            ELSE responseIsPartOfNegotiation
        END AS responseIsPartOfNegotiation
        ,cast(_APPENDEDDATE as DATE) as _APPENDEDDATE
        ,cast(Revision_Desc_Order as NUMBER(38,0)) as Revision_Desc_Order

    from transform_data
    )
select * from type_data