/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Repository\EnterpriseCloud\Snowflake\LZ_2_ODS-MySkills\KSMN_Table__MySkills_KSMNTable.SQL 
-newFile C:\Repository\EnterpriseCloud\dbt\lz_to_ods\models\myskills\KSMNTable.SQL 
-materialized incremental
-alias KSMNTable 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema MYSKILLS
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/12/2022 6:09:19 AM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='MYSKILLS_KSMN_TABLE',
    unique_key = ['TELKAICD']
) }}


with source_data as 
(
    SELECT  
         _Filename as _FILENAME 
        ,_Filedate as _FILEDATE 
        ,try_variant_get(JSONFIELD, '$["GYOMUYMD"]', 'STRING') AS GYOMUYMD 
        ,try_variant_get(JSONFIELD, '$["TELKAICD"]', 'STRING') AS TELKAICD 
        ,try_variant_get(JSONFIELD, '$["SEISNM"]', 'STRING') AS SEISNM 
        ,try_variant_get(JSONFIELD, '$["SEISNE"]', 'STRING') AS SEISNE 
        ,try_variant_get(JSONFIELD, '$["SSRYNM"]', 'STRING') AS SSRYNM 
        ,try_variant_get(JSONFIELD, '$["SSRYNE"]', 'STRING') AS SSRYNE 
        ,try_variant_get(JSONFIELD, '$["FKINM"]', 'STRING') AS FKINM 
        ,try_variant_get(JSONFIELD, '$["FKINE"]', 'STRING') AS FKINE 
        ,try_variant_get(JSONFIELD, '$["KKBASCD"]', 'STRING') AS KKBASCD 
        ,try_variant_get(JSONFIELD, '$["KUNICD"]', 'STRING') AS KUNICD 
        ,try_variant_get(JSONFIELD, '$["KSTUKACD"]', 'STRING') AS KSTUKACD 
        ,try_variant_get(JSONFIELD, '$["SOSIKKBN"]', 'STRING') AS SOSIKKBN 
        ,try_variant_get(JSONFIELD, '$["TELSYMD"]', 'STRING') AS TELSYMD 
        ,try_variant_get(JSONFIELD, '$["TACSYMD"]', 'STRING') AS TACSYMD 
        ,try_variant_get(JSONFIELD, '$["ZSBSYMD"]', 'STRING') AS ZSBSYMD 
        ,try_variant_get(JSONFIELD, '$["ZSKSYMD"]', 'STRING') AS ZSKSYMD 
        ,try_variant_get(JSONFIELD, '$["ZSKSSYMD"]', 'STRING') AS ZSKSSYMD 
        ,try_variant_get(JSONFIELD, '$["ZSKESYMD"]', 'STRING') AS ZSKESYMD 
        ,try_variant_get(JSONFIELD, '$["ZSK1YMD"]', 'STRING') AS ZSK1YMD 
        ,try_variant_get(JSONFIELD, '$["ZSK2YMD"]', 'STRING') AS ZSK2YMD 
        ,try_variant_get(JSONFIELD, '$["ZSNBYMD"]', 'STRING') AS ZSNBYMD 
        ,try_variant_get(JSONFIELD, '$["ZSYSYMD"]', 'STRING') AS ZSYSYMD 
        ,try_variant_get(JSONFIELD, '$["ZSTACYMD"]', 'STRING') AS ZSTACYMD 
        ,try_variant_get(JSONFIELD, '$["ZSSIZYMD"]', 'STRING') AS ZSSIZYMD 
        ,try_variant_get(JSONFIELD, '$["ZSSPYMD"]', 'STRING') AS ZSSPYMD 
        ,try_variant_get(JSONFIELD, '$["ZSGSYMD"]', 'STRING') AS ZSGSYMD 
        ,try_variant_get(JSONFIELD, '$["ZSNPYMD"]', 'STRING') AS ZSNPYMD 
        ,try_variant_get(JSONFIELD, '$["ZSTKYMD"]', 'STRING') AS ZSTKYMD 
        ,try_variant_get(JSONFIELD, '$["ZSKKYMD"]', 'STRING') AS ZSKKYMD 
        ,try_variant_get(JSONFIELD, '$["ZSKTYMD"]', 'STRING') AS ZSKTYMD 
        ,try_variant_get(JSONFIELD, '$["ZSKHYMD"]', 'STRING') AS ZSKHYMD 
        ,try_variant_get(JSONFIELD, '$["ZSNHYMD"]', 'STRING') AS ZSNHYMD 
        ,try_variant_get(JSONFIELD, '$["ZSNSYMD"]', 'STRING') AS ZSNSYMD 
        ,try_variant_get(JSONFIELD, '$["TSBSYMD"]', 'STRING') AS TSBSYMD 
        ,try_variant_get(JSONFIELD, '$["TSKSYMD"]', 'STRING') AS TSKSYMD 
        ,try_variant_get(JSONFIELD, '$["TSKSSYMD"]', 'STRING') AS TSKSSYMD 
        ,try_variant_get(JSONFIELD, '$["TSKESYMD"]', 'STRING') AS TSKESYMD 
        ,try_variant_get(JSONFIELD, '$["TSK1YMD"]', 'STRING') AS TSK1YMD 
        ,try_variant_get(JSONFIELD, '$["TSK2YMD"]', 'STRING') AS TSK2YMD 
        ,try_variant_get(JSONFIELD, '$["TSNBYMD"]', 'STRING') AS TSNBYMD 
        ,try_variant_get(JSONFIELD, '$["TSYSYMD"]', 'STRING') AS TSYSYMD 
        ,try_variant_get(JSONFIELD, '$["TSTACYMD"]', 'STRING') AS TSTACYMD 
        ,try_variant_get(JSONFIELD, '$["TSSITYMD"]', 'STRING') AS TSSITYMD 
        ,try_variant_get(JSONFIELD, '$["TSSPYMD"]', 'STRING') AS TSSPYMD 
        ,try_variant_get(JSONFIELD, '$["TSGSYMD"]', 'STRING') AS TSGSYMD 
        ,try_variant_get(JSONFIELD, '$["TSNPYMD"]', 'STRING') AS TSNPYMD 
        ,try_variant_get(JSONFIELD, '$["TSTKYMD"]', 'STRING') AS TSTKYMD 
        ,try_variant_get(JSONFIELD, '$["TSKKYMD"]', 'STRING') AS TSKKYMD 
        ,try_variant_get(JSONFIELD, '$["TSKTYMD"]', 'STRING') AS TSKTYMD 
        ,try_variant_get(JSONFIELD, '$["TSKHYMD"]', 'STRING') AS TSKHYMD 
        ,try_variant_get(JSONFIELD, '$["TSNHYMD"]', 'STRING') AS TSNHYMD 
        ,try_variant_get(JSONFIELD, '$["TSNSYMD"]', 'STRING') AS TSNSYMD 
        ,try_variant_get(JSONFIELD, '$["NODSKBN"]', 'STRING') AS NODSKBN 
        ,try_variant_get(JSONFIELD, '$["KKKSSYMD"]', 'STRING') AS KKKSSYMD 
        ,try_variant_get(JSONFIELD, '$["KKMSTYMD"]', 'STRING') AS KKMSTYMD 
        ,try_variant_get(JSONFIELD, '$["KKKTIYMD"]', 'STRING') AS KKKTIYMD 
        ,try_variant_get(JSONFIELD, '$["KNMHTYMD"]', 'STRING') AS KNMHTYMD 
        ,try_variant_get(JSONFIELD, '$["KGMKTYMD"]', 'STRING') AS KGMKTYMD 
        ,try_variant_get(JSONFIELD, '$["KOGMKYMD"]', 'STRING') AS KOGMKYMD 
        ,try_variant_get(JSONFIELD, '$["KNAMTYMD"]', 'STRING') AS KNAMTYMD 
        ,try_variant_get(JSONFIELD, '$["KAGMKYMD"]', 'STRING') AS KAGMKYMD 
        ,try_variant_get(JSONFIELD, '$["KGTMYMD"]', 'STRING') AS KGTMYMD 
        ,try_variant_get(JSONFIELD, '$["KKMSKYMD"]', 'STRING') AS KKMSKYMD 
        ,try_variant_get(JSONFIELD, '$["JKMSKYMD"]', 'STRING') AS JKMSKYMD 
        ,try_variant_get(JSONFIELD, '$["SCHEHYMD"]', 'STRING') AS SCHEHYMD 
        ,try_variant_get(JSONFIELD, '$["SOHAYMD"]', 'STRING') AS SOHAYMD 
        ,try_variant_get(JSONFIELD, '$["BATSYMD"]', 'STRING') AS BATSYMD 
        ,try_variant_get(JSONFIELD, '$["BATSFLG"]', 'STRING') AS BATSFLG 
        ,try_variant_get(JSONFIELD, '$["OLRIFLG"]', 'STRING') AS OLRIFLG 
        ,try_variant_get(JSONFIELD, '$["JYDHKBN"]', 'STRING') AS JYDHKBN 
        ,try_variant_get(JSONFIELD, '$["GBRKKBN"]', 'STRING') AS GBRKKBN 
        ,try_variant_get(JSONFIELD, '$["SKSDSKS"]', 'INTEGER') AS SKSDSKS 
        ,try_variant_get(JSONFIELD, '$["SKSDSYKS"]', 'INTEGER') AS SKSDSYKS 
        ,try_variant_get(JSONFIELD, '$["GYMHDK"]', 'STRING') AS GYMHDK 
        ,try_variant_get(JSONFIELD, '$["TORIYMD"]', 'STRING') AS TORIYMD 
        ,try_variant_get(JSONFIELD, '$["HUKSKNS"]', 'INTEGER') AS HUKSKNS 
        ,try_variant_get(JSONFIELD, '$["OLRKYMD"]', 'STRING') AS OLRKYMD 
        ,try_variant_get(JSONFIELD, '$["BTRKYMD"]', 'STRING') AS BTRKYMD 
        ,try_variant_get(JSONFIELD, '$["HMAKKBN"]', 'STRING') AS HMAKKBN 
        ,try_variant_get(JSONFIELD, '$["TIMESP"]', 'STRING') AS TIMESP 
        FROM {{ source("MYSKILLS", "KSMN_TABLE") }} 
        WHERE _Filedate = (SELECT MAX(_FileDate) FROM {{ source("MYSKILLS", "KSMN_TABLE") }}) 
        )
,transform_data as
(
    SELECT 
        source_data._FILENAME,
        source_data._FILEDATE,
        source_data.GYOMUYMD AS GYOMUYMD, 
        source_data.TELKAICD AS TELKAICD, 
        source_data.SEISNM AS SEISNM, 
        source_data.SEISNE AS SEISNE, 
        source_data.SSRYNM AS SSRYNM, 
        source_data.SSRYNE AS SSRYNE, 
        source_data.FKINM AS FKINM, 
        source_data.FKINE AS FKINE, 
        source_data.KKBASCD AS KKBASCD, 
        source_data.KUNICD AS KUNICD, 
        source_data.KSTUKACD AS KSTUKACD, 
        source_data.SOSIKKBN AS SOSIKKBN, 
        source_data.TELSYMD AS TELSYMD, 
        source_data.TACSYMD AS TACSYMD, 
        source_data.ZSBSYMD AS ZSBSYMD, 
        source_data.ZSKSYMD AS ZSKSYMD, 
        source_data.ZSKSSYMD AS ZSKSSYMD, 
        source_data.ZSKESYMD AS ZSKESYMD, 
        source_data.ZSK1YMD AS ZSK1YMD, 
        source_data.ZSK2YMD AS ZSK2YMD, 
        source_data.ZSNBYMD AS ZSNBYMD, 
        source_data.ZSYSYMD AS ZSYSYMD, 
        source_data.ZSTACYMD AS ZSTACYMD, 
        source_data.ZSSIZYMD AS ZSSIZYMD, 
        source_data.ZSSPYMD AS ZSSPYMD, 
        source_data.ZSGSYMD AS ZSGSYMD, 
        source_data.ZSNPYMD AS ZSNPYMD, 
        source_data.ZSTKYMD AS ZSTKYMD, 
        source_data.ZSKKYMD AS ZSKKYMD, 
        source_data.ZSKTYMD AS ZSKTYMD, 
        source_data.ZSKHYMD AS ZSKHYMD, 
        source_data.ZSNHYMD AS ZSNHYMD, 
        source_data.ZSNSYMD AS ZSNSYMD, 
        source_data.TSBSYMD AS TSBSYMD, 
        source_data.TSKSYMD AS TSKSYMD, 
        source_data.TSKSSYMD AS TSKSSYMD, 
        source_data.TSKESYMD AS TSKESYMD, 
        source_data.TSK1YMD AS TSK1YMD, 
        source_data.TSK2YMD AS TSK2YMD, 
        source_data.TSNBYMD AS TSNBYMD, 
        source_data.TSYSYMD AS TSYSYMD, 
        source_data.TSTACYMD AS TSTACYMD, 
        source_data.TSSITYMD AS TSSITYMD, 
        source_data.TSSPYMD AS TSSPYMD, 
        source_data.TSGSYMD AS TSGSYMD, 
        source_data.TSNPYMD AS TSNPYMD, 
        source_data.TSTKYMD AS TSTKYMD, 
        source_data.TSKKYMD AS TSKKYMD, 
        source_data.TSKTYMD AS TSKTYMD, 
        source_data.TSKHYMD AS TSKHYMD, 
        source_data.TSNHYMD AS TSNHYMD, 
        source_data.TSNSYMD AS TSNSYMD, 
        source_data.NODSKBN AS NODSKBN, 
        source_data.KKKSSYMD AS KKKSSYMD, 
        source_data.KKMSTYMD AS KKMSTYMD, 
        source_data.KKKTIYMD AS KKKTIYMD, 
        source_data.KNMHTYMD AS KNMHTYMD, 
        source_data.KGMKTYMD AS KGMKTYMD, 
        source_data.KOGMKYMD AS KOGMKYMD, 
        source_data.KNAMTYMD AS KNAMTYMD, 
        source_data.KAGMKYMD AS KAGMKYMD, 
        source_data.KGTMYMD AS KGTMYMD, 
        source_data.KKMSKYMD AS KKMSKYMD, 
        source_data.JKMSKYMD AS JKMSKYMD, 
        source_data.SCHEHYMD AS SCHEHYMD, 
        source_data.SOHAYMD AS SOHAYMD, 
        source_data.BATSYMD AS BATSYMD, 
        source_data.BATSFLG AS BATSFLG, 
        source_data.OLRIFLG AS OLRIFLG, 
        source_data.JYDHKBN AS JYDHKBN, 
        source_data.GBRKKBN AS GBRKKBN, 
        source_data.SKSDSKS AS SKSDSKS, 
        source_data.SKSDSYKS AS SKSDSYKS, 
        source_data.GYMHDK AS GYMHDK, 
        source_data.TORIYMD AS TORIYMD, 
        source_data.HUKSKNS AS HUKSKNS, 
        source_data.OLRKYMD AS OLRKYMD, 
        source_data.BTRKYMD AS BTRKYMD, 
        source_data.HMAKKBN AS HMAKKBN, 
        TO_DATE ( TO_TIMESTAMP_NTZ ( REPLACE ( REPLACE ( source_data.TIMESP , '/Date(' , '' ) , ')/' , '' ) ) ) AS TIMESP, 
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH -- Adds column to table on full refresh.  
        FROM source_data
        )
,type_data as 
(
    select
        _FILEDATE,
        _FILENAME,
        _AUDIT_LOG_ID as _AUDIT_LOG_ID,
        _ROW_HASH as _ROW_HASH,
        GYOMUYMD as GYOMUYMD,
        TELKAICD as TELKAICD,
        SEISNM as SEISNM,
        SEISNE as SEISNE,
        SSRYNM as SSRYNM,
        SSRYNE as SSRYNE,
        FKINM as FKINM,
        FKINE as FKINE,
        KKBASCD as KKBASCD,
        KUNICD as KUNICD,
        KSTUKACD as KSTUKACD,
        SOSIKKBN as SOSIKKBN,
        TELSYMD as TELSYMD,
        TACSYMD as TACSYMD,
        ZSBSYMD as ZSBSYMD,
        ZSKSYMD as ZSKSYMD,
        ZSKSSYMD as ZSKSSYMD,
        ZSKESYMD as ZSKESYMD,
        ZSK1YMD as ZSK1YMD,
        ZSK2YMD as ZSK2YMD,
        ZSNBYMD as ZSNBYMD,
        ZSYSYMD as ZSYSYMD,
        ZSTACYMD as ZSTACYMD,
        ZSSIZYMD as ZSSIZYMD,
        ZSSPYMD as ZSSPYMD,
        ZSGSYMD as ZSGSYMD,
        ZSNPYMD as ZSNPYMD,
        ZSTKYMD as ZSTKYMD,
        ZSKKYMD as ZSKKYMD,
        ZSKTYMD as ZSKTYMD,
        ZSKHYMD as ZSKHYMD,
        ZSNHYMD as ZSNHYMD,
        ZSNSYMD as ZSNSYMD,
        TSBSYMD as TSBSYMD,
        TSKSYMD as TSKSYMD,
        TSKSSYMD as TSKSSYMD,
        TSKESYMD as TSKESYMD,
        TSK1YMD as TSK1YMD,
        TSK2YMD as TSK2YMD,
        TSNBYMD as TSNBYMD,
        TSYSYMD as TSYSYMD,
        TSTACYMD as TSTACYMD,
        TSSITYMD as TSSITYMD,
        TSSPYMD as TSSPYMD,
        TSGSYMD as TSGSYMD,
        TSNPYMD as TSNPYMD,
        TSTKYMD as TSTKYMD,
        TSKKYMD as TSKKYMD,
        TSKTYMD as TSKTYMD,
        TSKHYMD as TSKHYMD,
        TSNHYMD as TSNHYMD,
        TSNSYMD as TSNSYMD,
        NODSKBN as NODSKBN,
        KKKSSYMD as KKKSSYMD,
        KKMSTYMD as KKMSTYMD,
        KKKTIYMD as KKKTIYMD,
        KNMHTYMD as KNMHTYMD,
        KGMKTYMD as KGMKTYMD,
        KOGMKYMD as KOGMKYMD,
        KNAMTYMD as KNAMTYMD,
        KAGMKYMD as KAGMKYMD,
        KGTMYMD as KGTMYMD,
        KKMSKYMD as KKMSKYMD,
        JKMSKYMD as JKMSKYMD,
        SCHEHYMD as SCHEHYMD,
        SOHAYMD as SOHAYMD,
        BATSYMD as BATSYMD,
        BATSFLG as BATSFLG,
        OLRIFLG as OLRIFLG,
        JYDHKBN as JYDHKBN,
        GBRKKBN as GBRKKBN,
        cast(SKSDSKS as NUMBER(38,0)) as SKSDSKS,
        cast(SKSDSYKS as NUMBER(38,0)) as SKSDSYKS,
        GYMHDK as GYMHDK,
        TORIYMD as TORIYMD,
        cast(HUKSKNS as NUMBER(38,0)) as HUKSKNS,
        OLRKYMD as OLRKYMD,
        BTRKYMD as BTRKYMD,
        HMAKKBN as HMAKKBN,
        cast(TIMESP as TIMESTAMP_NTZ) as TIMESP
    from transform_data
    )
select * from type_data