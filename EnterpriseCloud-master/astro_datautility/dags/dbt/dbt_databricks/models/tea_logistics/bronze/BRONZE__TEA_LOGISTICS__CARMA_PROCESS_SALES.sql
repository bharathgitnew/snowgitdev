/**********************************
File built from dbtConvert.ps1
parameters: 
-filename C:\Sources\Repos\EnterpriseCloud\Snowflake\LZ_2_ODS-Carma\PROCESSSALES__CARMA_PROCESSSALES.SQL 
-newFile C:\Sources\Repos\EnterpriseCloud\dbt\lz_to_ods\models\carma\PROCESS_SALES.SQL 
-materialized incremental
-alias PROCESS_SALES 
-incremental_strategy merge
-envVariable <<LZ>> 
-sourceSchema CARMA
-sourceDatabase LZ_DEV
-useDistinct no 
model file generated on: 1/10/2022 2:23:24 PM
***********************************/
{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='CARMA_PROCESS_SALES',
    unique_key = ['PROCESS_SALES_ID']
) }}


with source_data as 
(
    SELECT 
        _FILEDATE,
        _FILENAME,
        try_variant_get(JSONFIELD, '$["process_sales_id"]', 'DECIMAL(38,9)') AS process_sales_id, 
         try_variant_get(JSONFIELD, '$["rma_id"]', 'DECIMAL(38,9)') AS rma_id, 
         try_variant_get(JSONFIELD, '$["ovr_discrepancy_at_inv_wh"]', 'DECIMAL(38,9)') AS ovr_discrepancy_at_inv_wh, 
         try_variant_get(JSONFIELD, '$["ovr_man_pack_slip_shipstamp_id"]', 'DECIMAL(38,9)') AS ovr_man_pack_slip_shipstamp_id, 
         try_variant_get(JSONFIELD, '$["mis_relabelpart"]', 'DECIMAL(38,9)') AS mis_relabelpart, 
         try_variant_get(JSONFIELD, '$["mis_is_rma_for_mtr"]', 'DECIMAL(38,9)') AS mis_is_rma_for_mtr, 
         try_variant_get(JSONFIELD, '$["mis_original_part_found_at_wh"]', 'DECIMAL(38,9)') AS mis_original_part_found_at_wh, 
         try_variant_get(JSONFIELD, '$["mis_baan_discrepancy_corrected"]', 'DECIMAL(38,9)') AS mis_baan_discrepancy_corrected, 
         try_variant_get(JSONFIELD, '$["mis_replace_part_sent_consign"]', 'DECIMAL(38,9)') AS mis_replace_part_sent_consign, 
         try_variant_get(JSONFIELD, '$["mis_ship_foundpart"]', 'DECIMAL(38,9)') AS mis_ship_foundpart, 
         try_variant_get(JSONFIELD, '$["mis_ship_foundpart_shipstamp_id"]', 'DECIMAL(38,9)') AS mis_ship_foundpart_shipstamp_id, 
         try_variant_get(JSONFIELD, '$["dam_dam_by_customer"]', 'DECIMAL(38,9)') AS dam_dam_by_customer, 
         try_variant_get(JSONFIELD, '$["dam_part_is_repairable"]', 'DECIMAL(38,9)') AS dam_part_is_repairable, 
         try_variant_get(JSONFIELD, '$["dam_charge_bu_for_dam_part"]', 'DECIMAL(38,9)') AS dam_charge_bu_for_dam_part, 
         try_variant_get(JSONFIELD, '$["dam_enum_deliver_part_to_bu"]', 'DECIMAL(38,9)') AS dam_enum_deliver_part_to_bu, 
         try_variant_get(JSONFIELD, '$["doa_under_warranty"]', 'DECIMAL(38,9)') AS doa_under_warranty, 
         try_variant_get(JSONFIELD, '$["doa_repair_vend_credit_type_id"]', 'DECIMAL(38,9)') AS doa_repair_vend_credit_type_id, 
         try_variant_get(JSONFIELD, '$["doa_return_part_to_vendor"]', 'DECIMAL(38,9)') AS doa_return_part_to_vendor, 
         try_variant_get(JSONFIELD, '$["doa_adjust_doa_whse"]', 'DECIMAL(38,9)') AS doa_adjust_doa_whse, 
         try_variant_get(JSONFIELD, '$["doa_is_part_repairable"]', 'DECIMAL(38,9)') AS doa_is_part_repairable, 
         try_variant_get(JSONFIELD, '$["doa_return_vendor_shipstamp_id"]', 'DECIMAL(38,9)') AS doa_return_vendor_shipstamp_id, 
         try_variant_get(JSONFIELD, '$["to_inventory_whse_shipstamp_id"]', 'DECIMAL(38,9)') AS to_inventory_whse_shipstamp_id, 
         try_variant_get(JSONFIELD, '$["cub_type_id"]', 'DECIMAL(38,9)') AS cub_type_id, 
         try_variant_get(JSONFIELD, '$["cub_order_num"]', 'STRING')  AS cub_order_num, 
         try_variant_get(JSONFIELD, '$["cub_order_line_num"]', 'STRING')  AS cub_order_line_num, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["inactive_dt"]', 'STRING') ,'/Date()/')) AS inactive_dt, 
        TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["created_dt"]', 'STRING') ,'/Date()/')) AS created_dt, 
         try_variant_get(JSONFIELD, '$["active"]', 'DECIMAL(38,9)') AS active  
        FROM {{ source("CARMA", "PROCESS_SALES") }} as s
        WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source("CARMA", "PROCESS_SALES") }} as c 
                                                where s.try_variant_get(JSONFIELD, '$["process_sales_id"]', 'DECIMAL(38,9)') = c.try_variant_get(JSONFIELD, '$["process_sales_id"]', 'DECIMAL(38,9)')) 
        )
,transform_data as
(
    SELECT 
        _FILENAME,
        _FILEDATE,
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH,
        source_data.PROCESS_SALES_ID AS PROCESS_SALES_ID, 
        source_data.RMA_ID AS RMA_ID, 
        source_data.OVR_DISCREPANCY_AT_INV_WH AS OVR_DISCREPANCY_AT_INV_WH, 
        source_data.OVR_MAN_PACK_SLIP_SHIPSTAMP_ID AS OVR_MAN_PACK_SLIP_SHIPSTAMP_ID, 
        source_data.MIS_RELABELPART AS MIS_RELABELPART, 
        source_data.MIS_IS_RMA_FOR_MTR AS MIS_IS_RMA_FOR_MTR, 
        source_data.MIS_ORIGINAL_PART_FOUND_AT_WH AS MIS_ORIGINAL_PART_FOUND_AT_WH, 
        source_data.MIS_BAAN_DISCREPANCY_CORRECTED AS MIS_BAAN_DISCREPANCY_CORRECTED, 
        source_data.MIS_REPLACE_PART_SENT_CONSIGN AS MIS_REPLACE_PART_SENT_CONSIGN, 
        source_data.MIS_SHIP_FOUNDPART AS MIS_SHIP_FOUNDPART, 
        source_data.MIS_SHIP_FOUNDPART_SHIPSTAMP_ID AS MIS_SHIP_FOUNDPART_SHIPSTAMP_ID, 
        source_data.DAM_DAM_BY_CUSTOMER AS DAM_DAM_BY_CUSTOMER, 
        source_data.DAM_PART_IS_REPAIRABLE AS DAM_PART_IS_REPAIRABLE, 
        source_data.DAM_CHARGE_BU_FOR_DAM_PART AS DAM_CHARGE_BU_FOR_DAM_PART, 
        source_data.DAM_ENUM_DELIVER_PART_TO_BU AS DAM_ENUM_DELIVER_PART_TO_BU, 
        source_data.DOA_UNDER_WARRANTY AS DOA_UNDER_WARRANTY, 
        source_data.DOA_REPAIR_VEND_CREDIT_TYPE_ID AS DOA_REPAIR_VEND_CREDIT_TYPE_ID, 
        source_data.DOA_RETURN_PART_TO_VENDOR AS DOA_RETURN_PART_TO_VENDOR, 
        source_data.DOA_ADJUST_DOA_WHSE AS DOA_ADJUST_DOA_WHSE, 
        source_data.DOA_IS_PART_REPAIRABLE AS DOA_IS_PART_REPAIRABLE, 
        source_data.DOA_RETURN_VENDOR_SHIPSTAMP_ID AS DOA_RETURN_VENDOR_SHIPSTAMP_ID, 
        source_data.TO_INVENTORY_WHSE_SHIPSTAMP_ID AS TO_INVENTORY_WHSE_SHIPSTAMP_ID, 
        source_data.CUB_TYPE_ID AS CUB_TYPE_ID, 
        source_data.CUB_ORDER_NUM AS CUB_ORDER_NUM, 
        source_data.CUB_ORDER_LINE_NUM AS CUB_ORDER_LINE_NUM, 
        source_data.INACTIVE_DT AS INACTIVE_DT, 
        source_data.CREATED_DT AS CREATED_DT, 
        source_data.ACTIVE AS ACTIVE
        FROM source_data
        )
,type_data as 
(
    select
        CAST(_FILENAME AS VARCHAR(128)) AS _FILENAME,
        CAST(_FILEDATE AS TIMESTAMP_NTZ) AS _FILEDATE,
        CAST(_AUDIT_LOG_ID as VARCHAR(128)) as _AUDIT_LOG_ID,
        CAST(_ROW_HASH as VARCHAR(128)) as _ROW_HASH,
        cast(PROCESS_SALES_ID as NUMBER(38,0)) as PROCESS_SALES_ID,
        cast(RMA_ID as NUMBER(38,0)) as RMA_ID,
        cast(OVR_DISCREPANCY_AT_INV_WH as NUMBER(38,0)) as OVR_DISCREPANCY_AT_INV_WH,
        cast(OVR_MAN_PACK_SLIP_SHIPSTAMP_ID as NUMBER(38,0)) as OVR_MAN_PACK_SLIP_SHIPSTAMP_ID,
        cast(MIS_RELABELPART as NUMBER(38,0)) as MIS_RELABELPART,
        cast(MIS_IS_RMA_FOR_MTR as NUMBER(38,0)) as MIS_IS_RMA_FOR_MTR,
        cast(MIS_ORIGINAL_PART_FOUND_AT_WH as NUMBER(38,0)) as MIS_ORIGINAL_PART_FOUND_AT_WH,
        cast(MIS_BAAN_DISCREPANCY_CORRECTED as NUMBER(38,0)) as MIS_BAAN_DISCREPANCY_CORRECTED,
        cast(MIS_REPLACE_PART_SENT_CONSIGN as NUMBER(38,0)) as MIS_REPLACE_PART_SENT_CONSIGN,
        cast(MIS_SHIP_FOUNDPART as NUMBER(38,0)) as MIS_SHIP_FOUNDPART,
        cast(MIS_SHIP_FOUNDPART_SHIPSTAMP_ID as NUMBER(38,0)) as MIS_SHIP_FOUNDPART_SHIPSTAMP_ID,
        cast(DAM_DAM_BY_CUSTOMER as NUMBER(38,0)) as DAM_DAM_BY_CUSTOMER,
        cast(DAM_PART_IS_REPAIRABLE as NUMBER(38,0)) as DAM_PART_IS_REPAIRABLE,
        cast(DAM_CHARGE_BU_FOR_DAM_PART as NUMBER(38,0)) as DAM_CHARGE_BU_FOR_DAM_PART,
        cast(DAM_ENUM_DELIVER_PART_TO_BU as NUMBER(38,0)) as DAM_ENUM_DELIVER_PART_TO_BU,
        cast(DOA_UNDER_WARRANTY as NUMBER(38,0)) as DOA_UNDER_WARRANTY,
        cast(DOA_REPAIR_VEND_CREDIT_TYPE_ID as NUMBER(38,0)) as DOA_REPAIR_VEND_CREDIT_TYPE_ID,
        cast(DOA_RETURN_PART_TO_VENDOR as NUMBER(38,0)) as DOA_RETURN_PART_TO_VENDOR,
        cast(DOA_ADJUST_DOA_WHSE as NUMBER(38,0)) as DOA_ADJUST_DOA_WHSE,
        cast(DOA_IS_PART_REPAIRABLE as NUMBER(38,0)) as DOA_IS_PART_REPAIRABLE,
        cast(DOA_RETURN_VENDOR_SHIPSTAMP_ID as NUMBER(38,0)) as DOA_RETURN_VENDOR_SHIPSTAMP_ID,
        cast(TO_INVENTORY_WHSE_SHIPSTAMP_ID as NUMBER(38,0)) as TO_INVENTORY_WHSE_SHIPSTAMP_ID,
        cast(CUB_TYPE_ID as NUMBER(38,0)) as CUB_TYPE_ID,
        cast(CUB_ORDER_NUM as VARCHAR(16777216)) as CUB_ORDER_NUM,
        cast(CUB_ORDER_LINE_NUM as VARCHAR(16777216)) as CUB_ORDER_LINE_NUM,
        cast(INACTIVE_DT as TIMESTAMP_NTZ) as INACTIVE_DT,
        cast(CREATED_DT as TIMESTAMP_NTZ) as CREATED_DT,
        cast(ACTIVE as NUMBER(38,0)) as ACTIVE
    from transform_data
    )
select * from type_data