{{ config(
    materialized='tel_incremental',
    incremental_strategy='insert_overwrite',
    alias='SALES_CRM_ACCOUNT_REVENUE_FORECAST_PREVIOUS_HALF_ROLLUP',
    transient=false
) }}

with
Rollup
as
(
select distinct
    Revenue_Recognition_Criteria_Short, 
    Sales_Order_No,
    array_join(collect_set(Project_No), ', ')                              as Project_No,
    array_join(collect_set(Opportunity_ID), ', ')                          as Opportunity_ID,
	array_join(collect_set(Customer_Forecast_ID), ', ') 					as Customer_Forecast_ID,
	case when contains(array_join(collect_set(SALES_CATEGORY), ', '), 'New Equipment') then 'New Equipment'
        when contains(array_join(collect_set(SALES_CATEGORY), ', '), 'Used Equip w/Core') then 'Used Equip w/Core'
        when contains(array_join(collect_set(SALES_CATEGORY), ', '), 'Used Equip w/o Core') then 'Used Equip w/o Core'
        when contains(array_join(collect_set(SALES_CATEGORY), ', '), 'Used Equip (as is)') then 'Used Equip (as is)'
        when contains(array_join(collect_set(SALES_CATEGORY), ', '), 'Chamber') then 'Chamber'
        when contains(array_join(collect_set(SALES_CATEGORY), ', '), 'Pre-kit') then 'Pre-kit'
       	when contains(array_join(collect_set(SALES_CATEGORY), ', '), 'Start Up') then 'Start Up'
		when contains(array_join(collect_set(SALES_CATEGORY), ', '), 'On-site Mod') then 'On-site Mod'
		when contains(array_join(collect_set(SALES_CATEGORY), ', '), 'In-house Mod') then 'In-house Mod'
        when contains(array_join(collect_set(SALES_CATEGORY), ', '), 'Option') then 'Option'
        else '' end                                                 as Primary_Sales_Category,
    array_join(collect_set(Sales_Document_Item_No), ', ')                  as Sales_Document_Item_No,
    array_join(collect_set(Model), ', ')                                   as Model,
    array_join(collect_set(Order_Item_Opportunity), ', ')                  as Order_Item_Opportunity,
    array_join(collect_set(Opportunity_Title_Free_Text), ', ')             as Opportunity_Title_Free_Text,
    array_join(collect_set(ADJUSTED_CONFIDENCE_ACCOUNT_SHORT), ', ')       as ADJUSTED_CONFIDENCE_ACCOUNT_SHORT,
    array_join(collect_set(ADJUSTED_SERIAL_NO), ', ')                      as ADJUSTED_SERIAL_NO,
    array_join(collect_set(SALES_REPORTING_FLAG), ', ')                    as SALES_REPORTING_FLAG,
    array_join(collect_set(IS_PLACEHOLDER), ', ')                          as IS_PLACEHOLDER,
    array_join(collect_set(IS_LOANER), ', ')                               as IS_LOANER,
    max(LOAN_EXPIRATION_DATE)                                       as LOAN_EXPIRATION_DATE,
    array_join(collect_set(VPA), ', ')                                     as VPA,
    max(Adjusted_Ship_Date)                                         as Adjusted_Ship_Date,
    max(Adjusted_End_User_Sales_Date_Account)                       as Adjusted_End_User_Sales_Date_Account,
    sum(End_User_Sales_Amount_JPY)                                  as End_User_Sales_Amount_JPY,
    array_join(collect_set(Revenue_Recognition_Status), ', ')              as Revenue_Recognition_Status,
    array_join(collect_set(Booking_Sales_Status), ', ')                    as Booking_Sales_Status,
	max(ACCOUNT_REVENUE_FORECAST_FK_DATE),
	max(Beginning_of_Previous_FY_Half),
    max(End_of_Previous_FY_Half)
from {{ ref('GOLD__TEH_EQUIPMENT_SALES__TEL_SALES_CRM_ACCOUNT_REVENUE_FORECAST') }}
where Sales_Order_No is not null
    and Sales_Order_No <> ''
    and Revenue_Recognition_Criteria_Short is not null
    and Revenue_Recognition_Criteria_Short <> ''
group by Sales_Order_No, Revenue_Recognition_Criteria_Short
having max(ACCOUNT_REVENUE_FORECAST_FK_DATE) >= max(Beginning_of_Previous_FY_Half)
    and max(ACCOUNT_REVENUE_FORECAST_FK_DATE) <= max(End_of_Previous_FY_Half)
),
Flat1
as
(
select *,
    row_number() over (partition by SALES_ORDER_NO, Revenue_Recognition_Criteria_Short order by End_User_Sales_Amount_JPY desc)   as Row_No
from {{ ref('GOLD__TEH_EQUIPMENT_SALES__TEL_SALES_CRM_ACCOUNT_REVENUE_FORECAST') }}
where ACCOUNT_REVENUE_FORECAST_FK_DATE >= Beginning_of_Previous_FY_Half
    and ACCOUNT_REVENUE_FORECAST_FK_DATE <= End_of_Previous_FY_Half
	and Sales_Order_No is not null
    and Sales_Order_No <> ''
    and Revenue_Recognition_Criteria_Short is not null
    and Revenue_Recognition_Criteria_Short <> ''
),
Flat
as
(
select *
from Flat1
where Row_No = 1
),
SOURCE_DATA AS (
select
	flat.Sales_Account,
	flat.Sales_Region,
	flat.TEL_Sold_to_Party,
	flat.End_User,
	flat.FAB,
	flat.BU, 
	flat.BU_Group,
	flat.Sub_BU,
    rollup.Sales_Document_Item_No,
	rollup.Opportunity_ID,
	rollup.Project_No,
	rollup.Sales_Order_No,
	rollup.Customer_Forecast_ID,
	flat.Sales_Category_Group,
	rollup.Primary_Sales_Category 		as Sales_Category,
	rollup.Model, 
	rollup.Order_Item_Opportunity,
	flat.Order_Item_Sales_Document,
	rollup.Opportunity_Title_Free_Text,
	rollup.Sales_Reporting_Flag,
	rollup.Is_Placeholder,
	rollup.Adjusted_Confidence_Account_Short,
	flat.Confidence_BU_Short,
	rollup.Adjusted_Serial_No, 
	flat.Customer_Tool_ID,
	flat.Quote_No,
	flat.Purchase_Order_No,
	flat.Quantity,
	rollup.Is_Loaner,
	rollup.Loan_Expiration_Date,
	rollup.VPA,
	flat.Adjusted_Booking_Date_Account,
	flat.PO_Receipt_Date, 
	flat.Actual_Booking_Date,    
	flat.Is_Booking_Actual,
	rollup.Adjusted_Ship_Date, 
	rollup.Adjusted_End_User_Sales_Date_Account,
	flat.End_User_Sales_Date_BU,
    flat.Scheduled_Acceptance_TSR_Sign_Off_Date,
	flat.Actual_Acceptance_TSR_Sign_Off_Date,
	flat.Is_Sign_Off_Actual,
	-- Sales_Amount_JPY_Adjusted, --TEL's Sales Amount after adjustments
	rollup.End_User_Sales_Amount_JPY,  --Sales Amount to the customer
	rollup.Revenue_Recognition_Criteria_Short,
	rollup.Revenue_Recognition_Status,
	rollup.Booking_Sales_Status,
	flat.Actual_Sales_Date,
    flat.ACCOUNT_REVENUE_FORECAST_FK_DATE,
	flat.Account_Revenue_FY,   
	flat.Account_Revenue_FY_Half,  
	flat.Account_Revenue_FY_Q,
	flat.Account_Revenue_Beginning_of_FY,
	flat.Account_Revenue_End_of_FY,
	flat.Account_Revenue_Beginning_of_FY_Half,
	flat.Account_Revenue_End_of_FY_Half, 
	flat.Account_Revenue_Beginning_of_FY_Q,  
	flat.Account_Revenue_End_of_FY_Q,  
	flat.Beginning_of_Current_FY,
	flat.End_of_Current_FY,
	flat.Beginning_of_Current_FY_Half,
	flat.End_of_Current_FY_Half,
	flat.Beginning_of_Current_FY_Q,
	flat.End_of_Current_FY_Q,
	flat.Beginning_of_Previous_FY,
	flat.End_of_Previous_FY,
	flat.Beginning_of_Previous_FY_Half,
	flat.End_of_Previous_FY_Half,
	flat.Beginning_of_Previous_FY_Q,
	flat.End_of_Previous_FY_Q,
	flat.End_User_Code,
	flat.Data_Snapshot,
	flat.Data_Snapshot_Timestamp
from Rollup
    left outer join Flat on flat.Sales_Order_No = rollup.Sales_Order_No and flat.REVENUE_RECOGNITION_CRITERIA_SHORT = rollup.REVENUE_RECOGNITION_CRITERIA_SHORT
),
TRANSFORM_DATA AS (
SELECT
        '{{ invocation_id }}' AS _AUDIT_LOG_ID,
        SHA2('hash_me', 256) AS _ROW_HASH,
        SALES_ACCOUNT,
        SALES_REGION,
        TEL_SOLD_TO_PARTY,
        END_USER,
        FAB,
        BU,
        BU_GROUP,
        SUB_BU,
        SALES_DOCUMENT_ITEM_NO,
        OPPORTUNITY_ID,
        PROJECT_NO,
        SALES_ORDER_NO,
        CUSTOMER_FORECAST_ID,
        SALES_CATEGORY_GROUP,
        SALES_CATEGORY,
        MODEL,
        ORDER_ITEM_OPPORTUNITY,
        ORDER_ITEM_SALES_DOCUMENT,
        OPPORTUNITY_TITLE_FREE_TEXT,
        SALES_REPORTING_FLAG,
        IS_PLACEHOLDER,
        ADJUSTED_CONFIDENCE_ACCOUNT_SHORT,
        CONFIDENCE_BU_SHORT,
        ADJUSTED_SERIAL_NO,
        CUSTOMER_TOOL_ID,
        QUOTE_NO,
        PURCHASE_ORDER_NO,
        QUANTITY,
        IS_LOANER,
        LOAN_EXPIRATION_DATE,
        VPA,
        ADJUSTED_BOOKING_DATE_ACCOUNT,
        PO_RECEIPT_DATE,
        ACTUAL_BOOKING_DATE,
        IS_BOOKING_ACTUAL,
        ADJUSTED_SHIP_DATE,
        ADJUSTED_END_USER_SALES_DATE_ACCOUNT,
        END_USER_SALES_DATE_BU,
        SCHEDULED_ACCEPTANCE_TSR_SIGN_OFF_DATE,
        ACTUAL_ACCEPTANCE_TSR_SIGN_OFF_DATE,
        IS_SIGN_OFF_ACTUAL,
        END_USER_SALES_AMOUNT_JPY,
        REVENUE_RECOGNITION_CRITERIA_SHORT,
        REVENUE_RECOGNITION_STATUS,
        BOOKING_SALES_STATUS,
        ACTUAL_SALES_DATE,
        ACCOUNT_REVENUE_FORECAST_FK_DATE,
        ACCOUNT_REVENUE_FY,
        ACCOUNT_REVENUE_FY_HALF,
        ACCOUNT_REVENUE_FY_Q,
        ACCOUNT_REVENUE_BEGINNING_OF_FY,
        ACCOUNT_REVENUE_END_OF_FY,
        ACCOUNT_REVENUE_BEGINNING_OF_FY_HALF,
        ACCOUNT_REVENUE_END_OF_FY_HALF,
        ACCOUNT_REVENUE_BEGINNING_OF_FY_Q,
        ACCOUNT_REVENUE_END_OF_FY_Q,
        BEGINNING_OF_CURRENT_FY,
        END_OF_CURRENT_FY,
        BEGINNING_OF_CURRENT_FY_HALF,
        END_OF_CURRENT_FY_HALF,
        BEGINNING_OF_CURRENT_FY_Q,
        END_OF_CURRENT_FY_Q,
        BEGINNING_OF_PREVIOUS_FY,
        END_OF_PREVIOUS_FY,
        BEGINNING_OF_PREVIOUS_FY_HALF,
        END_OF_PREVIOUS_FY_HALF,
        BEGINNING_OF_PREVIOUS_FY_Q,
        END_OF_PREVIOUS_FY_Q,
        END_USER_CODE,
        DATA_SNAPSHOT,
        DATA_SNAPSHOT_TIMESTAMP
FROM SOURCE_DATA
)

,
TYPE_DATA AS (
SELECT
        cast(_AUDIT_LOG_ID as varchar(128)) as _AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH,
        SALES_ACCOUNT,
        SALES_REGION,
        TEL_SOLD_TO_PARTY,
        END_USER,
        FAB,
        BU,
        BU_GROUP,
        SUB_BU,
        SALES_DOCUMENT_ITEM_NO,
        OPPORTUNITY_ID,
        PROJECT_NO,
        SALES_ORDER_NO,
        CUSTOMER_FORECAST_ID,
        SALES_CATEGORY_GROUP,
        SALES_CATEGORY,
        MODEL,
        ORDER_ITEM_OPPORTUNITY,
        ORDER_ITEM_SALES_DOCUMENT,
        OPPORTUNITY_TITLE_FREE_TEXT,
        SALES_REPORTING_FLAG,
        IS_PLACEHOLDER,
        ADJUSTED_CONFIDENCE_ACCOUNT_SHORT,
        CONFIDENCE_BU_SHORT,
        ADJUSTED_SERIAL_NO,
        CUSTOMER_TOOL_ID,
        QUOTE_NO,
        PURCHASE_ORDER_NO,
        CAST(QUANTITY as NUMBER(38,0)) as QUANTITY,
        IS_LOANER,
        CAST(LOAN_EXPIRATION_DATE as DATE) as LOAN_EXPIRATION_DATE,
        VPA,
        CAST(ADJUSTED_BOOKING_DATE_ACCOUNT as DATE) as ADJUSTED_BOOKING_DATE_ACCOUNT,
        CAST(PO_RECEIPT_DATE as DATE) as PO_RECEIPT_DATE,
        CAST(ACTUAL_BOOKING_DATE as DATE) as ACTUAL_BOOKING_DATE,
        IS_BOOKING_ACTUAL,
        CAST(ADJUSTED_SHIP_DATE as DATE) as ADJUSTED_SHIP_DATE,
        CAST(ADJUSTED_END_USER_SALES_DATE_ACCOUNT as DATE) as ADJUSTED_END_USER_SALES_DATE_ACCOUNT,
        CAST(END_USER_SALES_DATE_BU as DATE) as END_USER_SALES_DATE_BU,
        CAST(SCHEDULED_ACCEPTANCE_TSR_SIGN_OFF_DATE as DATE) as SCHEDULED_ACCEPTANCE_TSR_SIGN_OFF_DATE,
        CAST(ACTUAL_ACCEPTANCE_TSR_SIGN_OFF_DATE as DATE) as ACTUAL_ACCEPTANCE_TSR_SIGN_OFF_DATE,
        IS_SIGN_OFF_ACTUAL,
        CAST(END_USER_SALES_AMOUNT_JPY as NUMBER(38,0)) as END_USER_SALES_AMOUNT_JPY,
        REVENUE_RECOGNITION_CRITERIA_SHORT,
        REVENUE_RECOGNITION_STATUS,
        BOOKING_SALES_STATUS,
        CAST(ACTUAL_SALES_DATE as DATE) as ACTUAL_SALES_DATE,
        CAST(ACCOUNT_REVENUE_FORECAST_FK_DATE as DATE) as ACCOUNT_REVENUE_FORECAST_FK_DATE,
        ACCOUNT_REVENUE_FY,
        ACCOUNT_REVENUE_FY_HALF,
        ACCOUNT_REVENUE_FY_Q,
        CAST(ACCOUNT_REVENUE_BEGINNING_OF_FY as DATE) as ACCOUNT_REVENUE_BEGINNING_OF_FY,
        CAST(ACCOUNT_REVENUE_END_OF_FY as DATE) as ACCOUNT_REVENUE_END_OF_FY,
        CAST(ACCOUNT_REVENUE_BEGINNING_OF_FY_HALF as DATE) as ACCOUNT_REVENUE_BEGINNING_OF_FY_HALF,
        CAST(ACCOUNT_REVENUE_END_OF_FY_HALF as DATE) as ACCOUNT_REVENUE_END_OF_FY_HALF,
        CAST(ACCOUNT_REVENUE_BEGINNING_OF_FY_Q as DATE) as ACCOUNT_REVENUE_BEGINNING_OF_FY_Q,
        CAST(ACCOUNT_REVENUE_END_OF_FY_Q as DATE) as ACCOUNT_REVENUE_END_OF_FY_Q,
        CAST(BEGINNING_OF_CURRENT_FY as DATE) as BEGINNING_OF_CURRENT_FY,
        CAST(END_OF_CURRENT_FY as DATE) as END_OF_CURRENT_FY,
        CAST(BEGINNING_OF_CURRENT_FY_HALF as DATE) as BEGINNING_OF_CURRENT_FY_HALF,
        CAST(END_OF_CURRENT_FY_HALF as DATE) as END_OF_CURRENT_FY_HALF,
        CAST(BEGINNING_OF_CURRENT_FY_Q as DATE) as BEGINNING_OF_CURRENT_FY_Q,
        CAST(END_OF_CURRENT_FY_Q as DATE) as END_OF_CURRENT_FY_Q,
        CAST(BEGINNING_OF_PREVIOUS_FY as DATE) as BEGINNING_OF_PREVIOUS_FY,
        CAST(END_OF_PREVIOUS_FY as DATE) as END_OF_PREVIOUS_FY,
        CAST(BEGINNING_OF_PREVIOUS_FY_HALF as DATE) as BEGINNING_OF_PREVIOUS_FY_HALF,
        CAST(END_OF_PREVIOUS_FY_HALF as DATE) as END_OF_PREVIOUS_FY_HALF,
        CAST(BEGINNING_OF_PREVIOUS_FY_Q as DATE) as BEGINNING_OF_PREVIOUS_FY_Q,
        CAST(END_OF_PREVIOUS_FY_Q as DATE) as END_OF_PREVIOUS_FY_Q,
        END_USER_CODE,
        CAST(DATA_SNAPSHOT as DATE) as DATA_SNAPSHOT,
        CAST(DATA_SNAPSHOT_TIMESTAMP as TIMESTAMP_NTZ) as DATA_SNAPSHOT_TIMESTAMP
FROM TRANSFORM_DATA
)
SELECT * FROM TYPE_DATA