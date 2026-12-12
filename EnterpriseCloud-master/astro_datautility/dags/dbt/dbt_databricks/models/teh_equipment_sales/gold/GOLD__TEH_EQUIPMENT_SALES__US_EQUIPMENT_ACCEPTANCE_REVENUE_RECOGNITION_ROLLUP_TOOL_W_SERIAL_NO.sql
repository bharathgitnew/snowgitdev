{{ config(
    materialized='tel_incremental',
	incremental_strategy='insert_overwrite',
    alias='US_EQUIPMENT_ACCEPTANCE_REVENUE_RECOGNITION_ROLLUP_TOOL_W_SERIAL_NO',
    transient=false
) }}

with
MachineData
as
(
select distinct
	array_join(collect_set(SERIAL_NUMBER), ', ')              as SERIAL_NUMBER,
	array_join(collect_set(CUSTOMER_TOOL_ID), ', ')           as CUSTOMER_TOOL_ID,
	array_join(collect_set(WISDOM_BU), ', ')                  as TEL_BU,
    array_join(collect_set(TEL_MODEL), ', ')                  as MODEL,
	array_join(collect_set(START_UP_STATUS), ', ')            as SYSTEM_STATUS,
	max(TEL_SHIP_DATE)                                 as SHIP_DATE,
	array_join(collect_set(PO_NO), ', ')                      as CUSTOMER_PURCHASE_ORDER,
	array_join(collect_set(right(TEL_SALES_ORDER, 9)), ', ')  as SALES_ORDER_NO
from {{ ref('GOLD__TEH_EQUIPMENT_SALES__WISDOM_GLOBAL_MACHINES') }}
where TEL_REGION = 'North America'
    and ACTIVE_FLAG = 'Active'
    and WISDOM_BU not in ('FSI', 'Epion')
    and TEL_SHIP_DATE >= '4/1/2020'
    and TEL_SALES_ORDER is not null
group by right(TEL_SALES_ORDER, 9)
),
-- FlatACCEquipwSN1
-- as
-- (
-- select
-- 	Sales_Order_No,
--     Order_Item,
--     SALES_CATEGORY_GROUP,
--     SALES_CATEGORY
--     BU_PLACEHOLDER,
--     SERIAL_NO,
--     PM_SERIAL_NO,
-- 	SHIP_MONTH,
--     SCHEDULED_CUSTOMS_CLEARAN_DATE,
--     CONFIRMED_CUSTOMS_CLEARAN_DATE,
--     case when CONFIRMED_CUSTOMS_CLEARAN_DATE is not null then CONFIRMED_CUSTOMS_CLEARAN_DATE
--         when SCHEDULED_CUSTOMS_CLEARAN_DATE is not null then SCHEDULED_CUSTOMS_CLEARAN_DATE
--         else SHIP_MONTH end                                                         as SHIP_DATE,
--     Is_Loaner,
--     QUANTITY,
--     Data_Snapshot,
-- 	Revenue_Recognition_Criteria_Short,
--     SALES_AMOUNT,
--     INTERNAL_COMMENTS,
--     row_number() over (partition by SERIAL_NO order by SALES_AMOUNT desc)           as row_number
-- from {{ ref('GOLD__TEH_EQUIPMENT_SALES__ACCOUNTING_EQUIPMENT_ACCEPTANCE_REVENUE_RECOGNITION_CURRENT_FLAT') }}
-- where SERIAL_NO is not null
--     and SERIAL_NO <> ''
--     and SERIAL_NO not ilike 'TBD'
--     and SERIAL_NO not ilike 'NONE'
--     and SERIAL_NO <> '0'
--     -- and SALES_AMOUNT <> 0
--     -- and MAIN_TOOL = 1
-- ),
-- FlatACCEquipwSN
-- as
-- (
-- select *
-- from FlatACCEquipwSN1
-- where row_number = 1
-- ),
IntelDecoupledEquipPrekPrep
as
(
select 
    ADJUSTED_SERIAL_NO                                                                                  as Adjusted_Serial_No_Distinct
from {{ ref('GOLD__TEH_EQUIPMENT_SALES__SALES_CRM_SALES_DOCUMENTS') }}
where SALES_CATEGORY_GROUP in ('Equipment', 'Pre-kit')
	and REVENUE_RECOGNITION_CRITERIA_SHORT = 'Acceptance'
    and ((END_USER_SALES_AMOUNT_JPY <> 0 and END_USER_SALES_AMOUNT_JPY is not null)
        or IS_LOANER = 'Yes'
        or startswith(VPA, 'Free'))
    and SALES_REPORTING_FLAG = 'Yes'
    and IS_PLACEHOLDER = 'No'
    and ADJUSTED_SERIAL_NO is not null 
    and ADJUSTED_SERIAL_NO <> ''
    and ADJUSTED_SERIAL_NO <> 'TBD'
    and case when CONFIDENCE_BU_SHORT is null then null else CONFIDENCE_BU_SHORT end not in ('L', 'D', 'G', '--')
    and SALES_ACCOUNT = 'Intel'
group by ADJUSTED_SERIAL_NO	
having max(ADJUSTED_SHIP_DATE)>= '4/1/2020'
    and (contains(array_join(collect_set(SALES_CATEGORY_GROUP), '||'), '||') and contains(array_join(collect_set(ifnull(PURCHASE_ORDER_NO, 'N/A')), '||'), '||'))
),
IntelDecoupledEquipPrekRollup
as
(
select
    array_join(collect_set(gs.Sales_Order_No), ', ')                                                        as Sales_Order_No_All,
    listagg(distinct gs.SALES_CATEGORY_GROUP, ', ') within group (order by SALES_CATEGORY_GROUP asc) as Sales_Category_Group_Distinct,
    case when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Equipment') then 'Equipment'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'New Equipment') then 'New Equipment'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Used Equip w/Core') then 'Used Equip w/Core'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Used Equip w/o Core') then 'Used Equip w/o Core'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Used Equip (as is)') then 'Used Equip (as is)'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Chamber') then 'Chamber'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Pre-kit') then 'Pre-kit'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Option') then 'Option'
        else '' 
    end                                                                                             as Primary_Sales_Category,
    array_join(collect_set(gs.Sales_Category), ', ')                                                       as Sales_Category_All,
    array_join(collect_set(gs.Product_Name), ', ')                                                         as Product_Name_All,
    -- array_join(collect_set(acc.Order_Item), ', ')                      as ACC_Product_Name_All,
    array_join(collect_set(gs.Serial_No), ', ')                                                            as Serial_No_Distinct,
    array_join(collect_set(crm.Serial_No), ', ')                                                           as CRM_Serial_No_Distinct,
    -- array_join(collect_set(crm.PM_SERIAL_NO), ', ')                    as CRM_PM_Serial_No_Distinct, 
    -- array_join(collect_set(acc.Serial_No), ', ')                       as ACC_Serial_No_Distinct,
    -- array_join(collect_set(acc.PM_SERIAL_NO), ', ')                    as ACC_PM_Serial_No_Distinct,
    array_join(collect_set(machine.SERIAL_NUMBER), ', ')                                                   as WISDOM_Serial_No,
    case when Serial_No_Distinct is not null and Serial_No_Distinct <> '' then Serial_No_Distinct
        when CRM_Serial_No_Distinct is not null and CRM_Serial_No_Distinct <> '' then CRM_Serial_No_Distinct 
        else WISDOM_Serial_No --is not null and WISDOM_Serial_No <> '' then WISDOM_Serial_No
        -- else ACC_Serial_No_Distinct 
    end                                                                                             as Adjusted_Serial_No,
    -- case when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, ', ', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, ',', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, ',', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, ',', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, '(', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, '(', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, '/', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, '/', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, ' ', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, ' ', 1)
    --     else case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                 else Adjusted_Serial_No end end                 as First_Serial_No,       
    max(gs.Customs_Clearance_Date)                                                                  as Customs_Clearance_Date_Max,
    max(crm.Ship_Date_Max)                                                                          as CRM_Ship_Date_Max,
    -- max(acc.Ship_Date)                                              as ACC_Ship_Date_Max,
    max(machine.Ship_Date)                                                                          as WISDOM_Ship_Date_Max,
    case when CRM_Ship_Date_Max is not null then CRM_Ship_Date_Max
        when Customs_Clearance_Date_Max is not null then Customs_Clearance_Date_Max
        -- when ACC_Ship_Date_Max is not null then ACC_Ship_Date_Max
        else WISDOM_Ship_Date_Max 
    end                                                                                             as Adjusted_Ship_Date,
    dateadd(day, 120, Adjusted_Ship_Date)                                                           as Ship_Date_Plus_120,
    dateadd(day, 180, Adjusted_Ship_Date)                                                           as Ship_Date_Plus_180,
    max(gs.Sales_Month)                                                                             as Sales_Month_Max,
    max(Sch_Sign_Off_Date_BU_Max)                                                                   as BU_Sign_Off_Date_Max,
    max(Sch_Sign_Off_Date_Account_Max)                                                              as Account_Sign_Off_Date_Max,
    max(crm.Scheduled_Acceptance_TSR_Sign_Off_Date_FE)                                              as WISDOM_Sign_Off_Date_Max,
    -- max(acc.Scheduled_Acceptance_Sign_Off_Date)                     as ACC_Sign_Off_Date_Max, 
    sum(gs.QUANTITY)                                                                                as Quantity_Summed,
    case when Quantity_Summed >= 2 then sum(gs.Sales_Amount)/Quantity_Summed 
        else sum(gs.Sales_Amount) 
    end                                                                                             as Sales_Amount_Summed,
    max(gs.Data_Snapshot)                                                                           as GS_Data_Snapshot_Max,
    max(crm.Data_Snapshot)                                                                          as CRM_Data_Snapshot_Max,
    -- max(acc.Data_Snapshot)                                          as ACC_Data_Snapshot_Max,
    -- split_part(array_join(array_sort(collect_set(gs.Sales_Order_No)), ', '), ', ', 1)    as First_Sales_Order_No,
    -- split_part(array_join(transform(array_sort(collect_list(struct(acc.SALES_ORDER_NO AS ord, acc.SALES_ORDER_NO AS val))), s -> s.val), ','), ',', 1)             as ACC_Sales_Order_No_First
    crm.PURCHASE_ORDER_NO,
    'Yes'                                                                                           as IS_INTEL_DECOUPLED    
from {{ ref('GOLD__TEH_EQUIPMENT_SALES__GS_EQUIPMENT_ACCEPTANCE_REVENUE_RECOGNITION_CURRENT_FLAT') }} gs
    left outer join {{ ref('GOLD__TEH_EQUIPMENT_SALES__SALES_CRM_EQUIPMENT_ACCEPTANCE_BASE_REVENUE_RECOGNITION') }} crm on crm.ADJUSTED_SERIAL_NO_DISTINCT = gs.SERIAL_NO 
                                                                                                            and crm.Primary_Sales_Category not in ('Chamber', 'Option')
    -- left outer join FlatACCEquipwSN acc on acc.Sales_Order_No = gs.Sales_Order_No
    left outer join MachineData machine on machine.Sales_Order_No = gs.Sales_Order_No
    left outer join IntelDecoupledEquipPreKPrep pre on pre.Adjusted_Serial_No_Distinct = gs.Serial_No
where gs.SERIAL_NO is not null
    and gs.SERIAL_NO <> ''
    and gs.SERIAL_NO not ilike 'TBD'
    and gs.SERIAL_NO not ilike 'NONE'
    and gs.SERIAL_NO <> '0'
    and gs.SALES_CATEGORY_GROUP in ('Equipment', 'Pre-kit')
    -- and (gs.Sales_Amount <> 0 and gs.Sales_Amount is not null)
    and gs.SALES_ACCOUNT = 'Intel'
    and pre.Adjusted_Serial_No_Distinct is not null
group by gs.SALES_CATEGORY_GROUP, gs.SERIAL_NO, crm.PURCHASE_ORDER_NO
),
IntelOtherEquipPrekRollup
as
(
select
    array_join(collect_set(gs.Sales_Order_No), ', ')                                                        as Sales_Order_No_All,
    listagg(distinct gs.SALES_CATEGORY_GROUP, ', ') within group (order by SALES_CATEGORY_GROUP asc) as Sales_Category_Group_Distinct,
    case when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Equipment') then 'Equipment'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'New Equipment') then 'New Equipment'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Used Equip w/Core') then 'Used Equip w/Core'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Used Equip w/o Core') then 'Used Equip w/o Core'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Used Equip (as is)') then 'Used Equip (as is)'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Chamber') then 'Chamber'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Pre-kit') then 'Pre-kit'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Option') then 'Option'
        else '' 
    end                                                                                             as Primary_Sales_Category,
    array_join(collect_set(gs.Sales_Category), ', ')                                                       as Sales_Category_All,
    array_join(collect_set(gs.Product_Name), ', ')                                                         as Product_Name_All,
    -- array_join(collect_set(acc.Order_Item), ', ')                      as ACC_Product_Name_All,
    array_join(collect_set(gs.Serial_No), ', ')                                                            as Serial_No_Distinct,
    array_join(collect_set(crm.Serial_No), ', ')                                                           as CRM_Serial_No_Distinct,
    -- array_join(collect_set(crm.PM_SERIAL_NO), ', ')                    as CRM_PM_Serial_No_Distinct, 
    -- array_join(collect_set(acc.Serial_No), ', ')                       as ACC_Serial_No_Distinct,
    -- array_join(collect_set(acc.PM_SERIAL_NO), ', ')                    as ACC_PM_Serial_No_Distinct,
    array_join(collect_set(machine.SERIAL_NUMBER), ', ')                                                   as WISDOM_Serial_No,
    case when Serial_No_Distinct is not null and Serial_No_Distinct <> '' then Serial_No_Distinct
        when CRM_Serial_No_Distinct is not null and CRM_Serial_No_Distinct <> '' then CRM_Serial_No_Distinct 
        else WISDOM_Serial_No --is not null and WISDOM_Serial_No <> '' then WISDOM_Serial_No
        -- else ACC_Serial_No_Distinct 
    end                                                                                             as Adjusted_Serial_No,
    -- case when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, ', ', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, ',', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, ',', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, ',', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, '(', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, '(', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, '/', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, '/', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, ' ', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, ' ', 1)
    --     else case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                 else Adjusted_Serial_No end end                 as First_Serial_No,       
    max(gs.Customs_Clearance_Date)                                                                  as Customs_Clearance_Date_Max,
    max(crm.Ship_Date_Max)                                                                          as CRM_Ship_Date_Max,
    -- max(acc.Ship_Date)                                              as ACC_Ship_Date_Max,
    max(machine.Ship_Date)                                                                          as WISDOM_Ship_Date_Max,
    case when CRM_Ship_Date_Max is not null then CRM_Ship_Date_Max
        when Customs_Clearance_Date_Max is not null then Customs_Clearance_Date_Max
        -- when ACC_Ship_Date_Max is not null then ACC_Ship_Date_Max
        else WISDOM_Ship_Date_Max 
    end                                                                                             as Adjusted_Ship_Date,
    dateadd(day, 120, Adjusted_Ship_Date)                                                           as Ship_Date_Plus_120,
    dateadd(day, 180, Adjusted_Ship_Date)                                                           as Ship_Date_Plus_180,
    max(gs.Sales_Month)                                                                             as Sales_Month_Max,
    max(Sch_Sign_Off_Date_BU_Max)                                                                   as BU_Sign_Off_Date_Max,
    max(Sch_Sign_Off_Date_Account_Max)                                                              as Account_Sign_Off_Date_Max,
    max(crm.Scheduled_Acceptance_TSR_Sign_Off_Date_FE)                                              as WISDOM_Sign_Off_Date_Max,
    -- max(acc.Scheduled_Acceptance_Sign_Off_Date)                     as ACC_Sign_Off_Date_Max, 
    sum(gs.QUANTITY)                                                                                as Quantity_Summed,
    case when Quantity_Summed >= 2 then sum(gs.Sales_Amount)/Quantity_Summed 
        else sum(gs.Sales_Amount) 
    end                                                                                             as Sales_Amount_Summed,
    max(gs.Data_Snapshot)                                                                           as GS_Data_Snapshot_Max,
    max(crm.Data_Snapshot)                                                                          as CRM_Data_Snapshot_Max,
    -- max(acc.Data_Snapshot)                                          as ACC_Data_Snapshot_Max,
    -- split_part(array_join(array_sort(collect_set(gs.Sales_Order_No)), ', '), ', ', 1)    as First_Sales_Order_No,
    -- split_part(array_join(transform(array_sort(collect_list(struct(acc.SALES_ORDER_NO AS ord, acc.SALES_ORDER_NO AS val))), s -> s.val), ','), ',', 1)             as ACC_Sales_Order_No_First
    array_join(collect_set(crm.PURCHASE_ORDER_NO), ', ')                                                   as PURCHASE_ORDER_NO,
    'No'                                                                                            as IS_INTEL_DECOUPLED    
from {{ ref('GOLD__TEH_EQUIPMENT_SALES__GS_EQUIPMENT_ACCEPTANCE_REVENUE_RECOGNITION_CURRENT_FLAT') }} gs
    left outer join {{ ref('GOLD__TEH_EQUIPMENT_SALES__SALES_CRM_EQUIPMENT_ACCEPTANCE_BASE_REVENUE_RECOGNITION') }} crm on crm.ADJUSTED_SERIAL_NO_DISTINCT = gs.SERIAL_NO 
                                                                                                            and crm.Primary_Sales_Category not in ('Pre-Kit', 'Option')
    -- left outer join FlatACCEquipwSN acc on acc.Sales_Order_No = gs.Sales_Order_No
    left outer join MachineData machine on machine.Sales_Order_No = gs.Sales_Order_No
    left outer join IntelDecoupledEquipPreKPrep pre on pre.Adjusted_Serial_No_Distinct = gs.Serial_No
where gs.SERIAL_NO is not null
    and gs.SERIAL_NO <> ''
    and gs.SERIAL_NO not ilike 'TBD'
    and gs.SERIAL_NO not ilike 'NONE'
    and gs.SERIAL_NO <> '0'
    and gs.SALES_CATEGORY_GROUP in ('Equipment', 'Pre-kit')
    -- and (gs.Sales_Amount <> 0 and gs.Sales_Amount is not null)
    and gs.SALES_ACCOUNT = 'Intel'
    and pre.Adjusted_Serial_No_Distinct is null
group by gs.SALES_CATEGORY_GROUP, gs.SERIAL_NO
),
StrategicRegionalRollup
as
(
select
    array_join(collect_set(gs.Sales_Order_No), ', ')                                                        as Sales_Order_No_All,
    listagg(distinct gs.SALES_CATEGORY_GROUP, ', ') within group (order by SALES_CATEGORY_GROUP asc) as Sales_Category_Group_Distinct,
    case when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Equipment') then 'Equipment'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'New Equipment') then 'New Equipment'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Used Equip w/Core') then 'Used Equip w/Core'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Used Equip w/o Core') then 'Used Equip w/o Core'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Used Equip (as is)') then 'Used Equip (as is)'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Chamber') then 'Chamber'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Pre-kit') then 'Pre-kit'
        when contains(array_join(collect_set(gs.SALES_CATEGORY), ', '), 'Option') then 'Option'
        else '' 
    end                                                                                             as Primary_Sales_Category,
    array_join(collect_set(gs.Sales_Category), ', ')                                                       as Sales_Category_All,
    array_join(collect_set(gs.Product_Name), ', ')                                                         as Product_Name_All,
    -- array_join(collect_set(acc.Order_Item), ', ')                      as ACC_Product_Name_All,
    array_join(collect_set(gs.Serial_No), ', ')                                                            as Serial_No_Distinct,
    array_join(collect_set(crm.Serial_No), ', ')                                                           as CRM_Serial_No_Distinct,
    -- array_join(collect_set(crm.PM_SERIAL_NO), ', ')                    as CRM_PM_Serial_No_Distinct, 
    -- array_join(collect_set(acc.Serial_No), ', ')                       as ACC_Serial_No_Distinct,
    -- array_join(collect_set(acc.PM_SERIAL_NO), ', ')                    as ACC_PM_Serial_No_Distinct,
    array_join(collect_set(machine.SERIAL_NUMBER), ', ')                                                   as WISDOM_Serial_No,
    case when Serial_No_Distinct is not null and Serial_No_Distinct <> '' then Serial_No_Distinct
        when CRM_Serial_No_Distinct is not null and CRM_Serial_No_Distinct <> '' then CRM_Serial_No_Distinct 
        else WISDOM_Serial_No --is not null and WISDOM_Serial_No <> '' then WISDOM_Serial_No
        -- else ACC_Serial_No_Distinct 
    end                                                                                             as Adjusted_Serial_No,
    -- case when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, ', ', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, ',', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, ',', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, ',', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, '(', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, '(', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, '/', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, '/', 1)
    --     when Adjusted_Serial_No <> split_part(Adjusted_Serial_No, ' ', 1) then split_part(case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                                                                                       else Adjusted_Serial_No end, ' ', 1)
    --     else case when ENDSWITH(Adjusted_Serial_No,'R') OR ENDSWITH(Adjusted_Serial_No,'P') then SUBSTR(Adjusted_Serial_No, 1, LENGTH(Adjusted_Serial_No)-1) 
    --                 else Adjusted_Serial_No end end                 as First_Serial_No,       
    max(gs.Customs_Clearance_Date)                                                                  as Customs_Clearance_Date_Max,
    max(crm.Ship_Date_Max)                                                                          as CRM_Ship_Date_Max,
    -- max(acc.Ship_Date)                                              as ACC_Ship_Date_Max,
    max(machine.Ship_Date)                                                                          as WISDOM_Ship_Date_Max,
    case when CRM_Ship_Date_Max is not null then CRM_Ship_Date_Max
        when Customs_Clearance_Date_Max is not null then Customs_Clearance_Date_Max
        -- when ACC_Ship_Date_Max is not null then ACC_Ship_Date_Max
        else WISDOM_Ship_Date_Max 
    end                                                                                             as Adjusted_Ship_Date,
    dateadd(day, 120, Adjusted_Ship_Date)                                                           as Ship_Date_Plus_120,
    dateadd(day, 180, Adjusted_Ship_Date)                                                           as Ship_Date_Plus_180,
    max(gs.Sales_Month)                                                                             as Sales_Month_Max,
    max(Sch_Sign_Off_Date_BU_Max)                                                                   as BU_Sign_Off_Date_Max,
    max(Sch_Sign_Off_Date_Account_Max)                                                              as Account_Sign_Off_Date_Max,
    max(crm.Scheduled_Acceptance_TSR_Sign_Off_Date_FE)                                              as WISDOM_Sign_Off_Date_Max,
    -- max(acc.Scheduled_Acceptance_Sign_Off_Date)                     as ACC_Sign_Off_Date_Max, 
    sum(gs.QUANTITY)                                                                                as Quantity_Summed,
    case when Quantity_Summed >= 2 then sum(gs.Sales_Amount)/Quantity_Summed 
        else sum(gs.Sales_Amount) 
    end                                                                                             as Sales_Amount_Summed,
    max(gs.Data_Snapshot)                                                                           as GS_Data_Snapshot_Max,
    max(crm.Data_Snapshot)                                                                          as CRM_Data_Snapshot_Max,
    -- max(acc.Data_Snapshot)                                          as ACC_Data_Snapshot_Max,
    -- split_part(array_join(array_sort(collect_set(gs.Sales_Order_No)), ', '), ', ', 1)    as First_Sales_Order_No,
    -- split_part(array_join(transform(array_sort(collect_list(struct(acc.SALES_ORDER_NO AS ord, acc.SALES_ORDER_NO AS val))), s -> s.val), ','), ',', 1)             as ACC_Sales_Order_No_First
    array_join(array_sort(collect_set(ifnull(crm.PURCHASE_ORDER_NO, 'N/A'))), '||')   as PURCHASE_ORDER_NO,
    'No'                                                                                            as IS_INTEL_DECOUPLED    
from {{ ref('GOLD__TEH_EQUIPMENT_SALES__GS_EQUIPMENT_ACCEPTANCE_REVENUE_RECOGNITION_CURRENT_FLAT') }} gs
    left outer join {{ ref('GOLD__TEH_EQUIPMENT_SALES__SALES_CRM_EQUIPMENT_ACCEPTANCE_BASE_REVENUE_RECOGNITION') }} crm on crm.ADJUSTED_SERIAL_NO_DISTINCT = gs.SERIAL_NO 
                                                                                                            and crm.Primary_Sales_Category not in ('Pre-Kit', 'Option')
    -- left outer join FlatACCEquipwSN acc on acc.Sales_Order_No = gs.Sales_Order_No
    left outer join MachineData machine on machine.Sales_Order_No = gs.Sales_Order_No
where gs.SERIAL_NO is not null
    and gs.SERIAL_NO <> ''
    and gs.SERIAL_NO not ilike 'TBD'
    and gs.SERIAL_NO not ilike 'NONE'
    and gs.SERIAL_NO <> '0'
    and gs.SALES_CATEGORY_GROUP in ('Equipment', 'Pre-kit')
    -- and (gs.Sales_Amount <> 0 and gs.Sales_Amount is not null)
    and gs.SALES_ACCOUNT <> 'Intel'
group by gs.SALES_CATEGORY_GROUP, gs.SERIAL_NO
),
AllAcceptanceRevRec
as
(
select *
from IntelDecoupledEquipPrekRollup

union all
select *
from IntelOtherEquipPrekRollup

union all
select *
from StrategicRegionalRollup
),
FirstRecordwSNEquip
as
(
select
	gs.Sales_Account,
	gs.Sales_Region,
	case when crm.SOLD_TO_PARTY is not null then crm.SOLD_TO_PARTY
	    else gs.Sold_to_Party 
    end           as Sold_to_Party,
    case when crm.END_USER is not null then crm.END_USER
	    else gs.End_User 
    end                as End_User,
	gs.FAB,
    gs.BU,
	gs.Sub_BU,
	gs.BU_Group,
    gs.Sales_Order_No,
    gs.Sales_Category_Group,
    gs.Sales_Category,
    crm.ORDER_ITEM_OPPORTUNITY,
    crm.ORDER_ITEM_SALES_DOCUMENT_ALL,
    crm.OPPORTUNITY_TITLE_FREE_TEXT,
    crm.OPPORTUNITY_ID_DISTINCT,
    crm.SALES_DOCUMENT_ITEM_NO_ALL,
    crm.PROJECT_NO_DISTINCT,
	crm.Model                           as CRM_Model,
    machine.Model                       as WISDOM_Model,
    case when CRM_Model is null then WISDOM_Model
        else CRM_Model 
    end                                 as Model,
    gs.SERIAL_NO                        as GS_Serial_No,                     
    crm.ADJUSTED_SERIAL_NO_DISTINCT     as CRM_Serial_No,
    machine.SERIAL_NUMBER               as WISDOM_Serial_No,
    case when GS_Serial_No is not null and GS_Serial_No <> '' then GS_Serial_No
        when CRM_Serial_No is not null and CRM_Serial_No <> '' then CRM_Serial_No
        else WISDOM_Serial_No 
    end                                 as Serial_No,
    crm.CUSTOMER_TOOL_ID                as CRM_Customer_Tool_ID,
    machine.Customer_Tool_ID            as WISDOM_Customer_Tool_ID,
    case when CRM_Customer_Tool_ID is null then WISDOM_Customer_Tool_ID
        else CRM_Customer_Tool_ID 
    end                                 as CUSTOMER_TOOL_ID,
    crm.SALES_REPORTING_FLAG,
    gs.Is_Placeholder,
    -- crm.END_USER_BOOKING_DATE_BU_MAX,
    crm.IS_BOOKING_ACTUAL,
    crm.QUOTE_NO,
    crm.PURCHASE_ORDER_NO               as CRM_PO_No,
    machine.CUSTOMER_PURCHASE_ORDER     as WISDOM_PO_No,
    case when CRM_PO_No is null then WISDOM_PO_No
        else CRM_PO_No 
    end                                 as PURCHASE_ORDER_NO,
    -- crm.END_USER_SALES_DATE_BU_MAX,
    -- crm.END_USER_SALES_DATE_ACCOUNT_MAX,
    crm.ACTUAL_SALES_DATE_MAX,
    crm.IS_SIGN_OFF_WAVED,
	crm.REVENUE_RECOGNITION_STATUS_DISTINCT,
    crm.BOOKING_SALES_STATUS,
    machine.SYSTEM_STATUS               as Machine_Status,
    gs.Is_Loaner,
    crm.LOAN_EXPIRATION_DATE,
    crm.VPA,
    gs.Revenue_Recognition_Criteria_Short,
    crm.ACCOUNT_SALES_PERSON,
    crm.BU_SALES_PERSON,
    crm.BU_COMMENTS			            as CRM_BU_COMMENTS,
    -- acc.Internal_Comments,
    -- case when CRM_BU_COMMENTS is null and CRM_BU_COMMENTS = '' then acc.Internal_Comments
        -- else 
    CRM_BU_COMMENTS                     as BU_COMMENTS,
    crm.ACCOUNT_COMMENTS,
    crm.SALES_COMMENTS_TO_SAP,
    crm.ASSISTANTS_COMMENTS_FROM_SAP,
	gs.Data_Type,
    gs.Budget_Type,
	gs.Quantity,
    gs.End_User_Code,
    ACCOUNT_REVENUE_FY,
    ACCOUNT_REVENUE_FY_HALF,
    ACCOUNT_REVENUE_FY_Q,
	-- gs.Beginning_of_Current_FY,
	-- gs.End_of_Current_FY,
	-- gs.Beginning_of_Current_FY_Half,
	-- gs.End_of_Current_FY_Half,
	-- gs.Beginning_of_Current_FY_Q,
	-- gs.End_of_Current_FY_Q,
    row_number() over (partition by gs.SALES_CATEGORY_GROUP, gs.SERIAL_NO order by gs.SALES_ORDER_NO desc) as row_number
from {{ ref('GOLD__TEH_EQUIPMENT_SALES__GS_EQUIPMENT_ACCEPTANCE_REVENUE_RECOGNITION_CURRENT_FLAT') }} gs
    left outer join {{ ref('GOLD__TEH_EQUIPMENT_SALES__SALES_CRM_EQUIPMENT_ACCEPTANCE_BASE_REVENUE_RECOGNITION') }} crm on crm.ADJUSTED_SERIAL_NO_DISTINCT = gs.SERIAL_NO 
                                                                                                            and crm.PRIMARY_SALES_CATEGORY not in ('Pre-kit', 'Option')
    left outer join MachineData machine on machine.Sales_Order_No = gs.Sales_Order_No
    -- left outer join FlatACCEquipwSN acc on acc.Sales_Order_No = gs.Sales_Order_No
where gs.SERIAL_NO is not null 
    and gs.SERIAL_NO <> ''
    and gs.SERIAL_NO not ilike 'TBD' 
    and gs.SERIAL_NO not ilike 'NONE'
    and gs.SERIAL_NO <> '0'
    and gs.Sales_Category_Group in ('Equipment', 'Pre-kit')
    -- and gs.Sales_Amount <> 0
    -- and gs.Quantity = 1
),
SOURCE_DATA AS (
select
    CommonDate.fiscal_year_quarter_short_text       as GS_FY_Q,
    ACCOUNT_REVENUE_FY_Q                            as Account_FY_Q,
    'Risk'                                          as Risk_Upside,
    flat.Sales_Account,
    flat.Sales_Region,
    flat.Sold_to_Party,
    flat.End_User,
    flat.FAB,
    flat.BU,
    flat.BU_Group,
    flat.Sub_BU,
    rollup.Sales_Category_Group_Distinct            as Sales_Category_Group,
    rollup.Sales_Category_All,
    rollup.Primary_Sales_Category,
    rollup.Product_Name_All,
    flat.OPPORTUNITY_TITLE_FREE_TEXT                as Product_Details,
    -- rollup.ACC_Product_Name_All  
    flat.OPPORTUNITY_ID_DISTINCT,
    flat.Sales_Document_Item_No_All,
    flat.OPPORTUNITY_TITLE_FREE_TEXT,
    PROJECT_NO_DISTINCT,
    rollup.Sales_Order_No_All,
	flat.Model,
    rollup.Adjusted_Serial_No,
	flat.CUSTOMER_TOOL_ID,
    Machine_Status,
    rollup.Adjusted_Ship_Date,
    rollup.Ship_Date_Plus_120,
    rollup.Ship_Date_Plus_180,
    rollup.Sales_Month_Max,
    BU_Sign_Off_Date_Max,
    Account_Sign_Off_Date_Max,
    WISDOM_Sign_Off_Date_Max,
    -- END_USER_SALES_DATE_BU_MAX,
    -- END_USER_SALES_DATE_ACCOUNT_MAX,
    ACTUAL_SALES_DATE_MAX,
    flat.IS_SIGN_OFF_WAVED,
    flat.Is_Loaner,
    flat.LOAN_EXPIRATION_DATE,
    VPA,
    REVENUE_RECOGNITION_STATUS_DISTINCT,
    BOOKING_SALES_STATUS,
    rollup.Sales_Amount_Summed,
    flat.Revenue_Recognition_Criteria_Short,
    flat.Sales_Reporting_Flag,
    flat.Is_Placeholder,
    -- END_USER_BOOKING_DATE_BU_MAX,
    IS_BOOKING_ACTUAL,
    QUOTE_NO,
	rollup.PURCHASE_ORDER_NO,
    ACCOUNT_SALES_PERSON,
    BU_SALES_PERSON,
	ACCOUNT_COMMENTS,
    BU_COMMENTS,
    SALES_COMMENTS_TO_SAP,
    ASSISTANTS_COMMENTS_FROM_SAP,
    flat.Data_Type,
    Budget_Type,
    End_User_Code,
    rollup.GS_Data_Snapshot_Max                     as GS_Data_Snapshot,
    rollup.CRM_Data_Snapshot_Max                    as CRM_Data_Snapshot,
    null                                            as ACC_Data_Snapshot, --rollup.ACC_Data_Snapshot_Max
    rollup.Quantity_Summed,
    rollup.Sales_Month_Max                          as GS_FK_Date,
    CommonDate.fiscal_year_short_text               as GS_FY,
    CommonDate.fiscal_year_half_year_short_text_alt as GS_FY_Half,
    ACCOUNT_REVENUE_FY                              as Account_FY,
    ACCOUNT_REVENUE_FY_HALF                         as Account_FY_Half,
    rollup.IS_INTEL_DECOUPLED
    -- TO_DATE(CommonDate.quarter_beginning_date)      as Beginning_of_GS_FY_Q,
    -- TO_DATE(CommonDate.quarter_ending_date)         as End_of_GS_FY_Q,
	-- Beginning_of_Current_FY,
	-- End_of_Current_FY,
	-- Beginning_of_Current_FY_Half,
	-- End_of_Current_FY_Half,
	-- Beginning_of_Current_FY_Q,
	-- End_of_Current_FY_Q
from AllAcceptanceRevRec rollup
    left outer join FirstRecordwSNEquip flat on flat.SERIAL_NO = rollup.Adjusted_Serial_No 
                                                and flat.Sales_Category_Group = split_part(rollup.Sales_Category_Group_Distinct, ',', 1)
                                                and flat.row_number = 1
    left outer join {{ source('STATIC_OBJECTS', 'CALENDARDATE') }} CommonDate on CommonDate.CALENDAR_DATE = GS_FK_Date
),
TRANSFORM_DATA AS (
SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        GS_FY_Q,
        ACCOUNT_FY_Q,
        RISK_UPSIDE,
        SALES_ACCOUNT,
        SALES_REGION,
        SOLD_TO_PARTY,
        END_USER,
        FAB,
        BU,
        BU_GROUP,
        SUB_BU,
        SALES_CATEGORY_GROUP,
        SALES_CATEGORY_ALL,
        PRIMARY_SALES_CATEGORY,
        PRODUCT_NAME_ALL,
        PRODUCT_DETAILS,
        OPPORTUNITY_ID_DISTINCT,
        SALES_DOCUMENT_ITEM_NO_ALL,
        OPPORTUNITY_TITLE_FREE_TEXT,
        PROJECT_NO_DISTINCT,
        SALES_ORDER_NO_ALL,
        MODEL,
        ADJUSTED_SERIAL_NO,
        CUSTOMER_TOOL_ID,
        MACHINE_STATUS,
        ADJUSTED_SHIP_DATE,
        SHIP_DATE_PLUS_120,
        SHIP_DATE_PLUS_180,
        SALES_MONTH_MAX,
        BU_SIGN_OFF_DATE_MAX,
        ACCOUNT_SIGN_OFF_DATE_MAX,
        WISDOM_SIGN_OFF_DATE_MAX,
        ACTUAL_SALES_DATE_MAX,
        IS_SIGN_OFF_WAVED,
        IS_LOANER,
        LOAN_EXPIRATION_DATE,
        VPA,
        REVENUE_RECOGNITION_STATUS_DISTINCT,
        BOOKING_SALES_STATUS,
        SALES_AMOUNT_SUMMED,
        REVENUE_RECOGNITION_CRITERIA_SHORT,
        SALES_REPORTING_FLAG,
        IS_PLACEHOLDER,
        IS_BOOKING_ACTUAL,
        QUOTE_NO,
        PURCHASE_ORDER_NO,
        ACCOUNT_SALES_PERSON,
        BU_SALES_PERSON,
        ACCOUNT_COMMENTS,
        BU_COMMENTS,
        SALES_COMMENTS_TO_SAP,
        ASSISTANTS_COMMENTS_FROM_SAP,
        DATA_TYPE,
        BUDGET_TYPE,
        END_USER_CODE,
        GS_DATA_SNAPSHOT,
        CRM_DATA_SNAPSHOT,
        ACC_DATA_SNAPSHOT,
        QUANTITY_SUMMED,
        GS_FK_DATE,
        GS_FY,
        GS_FY_HALF,
        ACCOUNT_FY,
        ACCOUNT_FY_HALF,
        IS_INTEL_DECOUPLED
FROM SOURCE_DATA
)

,
TYPE_DATA AS (
select
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        GS_FY_Q,
        ACCOUNT_FY_Q,
        RISK_UPSIDE,
        SALES_ACCOUNT,
        SALES_REGION,
        SOLD_TO_PARTY,
        END_USER,
        FAB,
        BU,
        BU_GROUP,
        SUB_BU,
        SALES_CATEGORY_GROUP,
        SALES_CATEGORY_ALL,
        PRIMARY_SALES_CATEGORY,
        PRODUCT_NAME_ALL,
        PRODUCT_DETAILS,
        OPPORTUNITY_ID_DISTINCT,
        SALES_DOCUMENT_ITEM_NO_ALL,
        OPPORTUNITY_TITLE_FREE_TEXT,
        PROJECT_NO_DISTINCT,
        SALES_ORDER_NO_ALL,
        MODEL,
        ADJUSTED_SERIAL_NO,
        CUSTOMER_TOOL_ID,
        MACHINE_STATUS,
        CAST(ADJUSTED_SHIP_DATE as DATE) as ADJUSTED_SHIP_DATE,
        CAST(SHIP_DATE_PLUS_120 as DATE) as SHIP_DATE_PLUS_120,
        CAST(SHIP_DATE_PLUS_180 as DATE) as SHIP_DATE_PLUS_180,
        CAST(SALES_MONTH_MAX as DATE) as SALES_MONTH_MAX,
        CAST(BU_SIGN_OFF_DATE_MAX as DATE) as BU_SIGN_OFF_DATE_MAX,
        CAST(ACCOUNT_SIGN_OFF_DATE_MAX as DATE) as ACCOUNT_SIGN_OFF_DATE_MAX,
        CAST(WISDOM_SIGN_OFF_DATE_MAX as DATE) as WISDOM_SIGN_OFF_DATE_MAX,
        CAST(ACTUAL_SALES_DATE_MAX as DATE) as ACTUAL_SALES_DATE_MAX,
        IS_SIGN_OFF_WAVED,
        IS_LOANER,
        CAST(LOAN_EXPIRATION_DATE as DATE) as LOAN_EXPIRATION_DATE,
        VPA,
        REVENUE_RECOGNITION_STATUS_DISTINCT,
        BOOKING_SALES_STATUS,
        CAST(SALES_AMOUNT_SUMMED as NUMBER(38,10)) as SALES_AMOUNT_SUMMED,
        REVENUE_RECOGNITION_CRITERIA_SHORT,
        SALES_REPORTING_FLAG,
        IS_PLACEHOLDER,
        IS_BOOKING_ACTUAL,
        QUOTE_NO,
        PURCHASE_ORDER_NO,
        ACCOUNT_SALES_PERSON,
        BU_SALES_PERSON,
        ACCOUNT_COMMENTS,
        BU_COMMENTS,
        SALES_COMMENTS_TO_SAP,
        ASSISTANTS_COMMENTS_FROM_SAP,
        DATA_TYPE,
        BUDGET_TYPE,
        END_USER_CODE,
        CAST(GS_DATA_SNAPSHOT as DATE) as GS_DATA_SNAPSHOT,
        CAST(CRM_DATA_SNAPSHOT as DATE) as CRM_DATA_SNAPSHOT,
        ACC_DATA_SNAPSHOT,
        CAST(QUANTITY_SUMMED as NUMBER(38,0)) as QUANTITY_SUMMED,
        CAST(GS_FK_DATE as DATE) as GS_FK_DATE,
        GS_FY,
        GS_FY_HALF,
        ACCOUNT_FY,
        ACCOUNT_FY_HALF,
        CAST(IS_INTEL_DECOUPLED as VARCHAR(3)) as IS_INTEL_DECOUPLED
from transform_data
)
SELECT * FROM TYPE_DATA