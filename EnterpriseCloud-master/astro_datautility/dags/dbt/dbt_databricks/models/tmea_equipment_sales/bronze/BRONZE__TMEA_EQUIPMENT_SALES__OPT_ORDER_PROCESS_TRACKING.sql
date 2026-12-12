{{ config(
        materialized='tel_incremental'
        ,incremental_strategy='insert_overwrite'
        ,alias='OPT_ORDER_PROCESS_TRACKING'
        ,unique_key = ['']
        ,transient=false
) }}

with source_data as
(
    SELECT
	try_variant_get(JSONFIELD, '$["ID"]', 'NUMBER(38,0)') AS ID,
	try_variant_get(JSONFIELD, '$["Opportunity_ID"]', 'STRING') AS OPPORTUNITY_ID,
    try_variant_get(JSONFIELD, '$["Original_Opportunity_ID"]', 'STRING') AS ORIGINAL_OPPORTUNITY_ID,
	try_variant_get(JSONFIELD, '$["Status"]', 'STRING') AS STATUS,
	try_variant_get(JSONFIELD, '$["Title"]', 'STRING') AS TITLE,
	try_variant_get(JSONFIELD, '$["Is_Active_Header"]', 'STRING') AS IS_ACTIVE_HEADER,
	try_variant_get(JSONFIELD, '$["Created_By_Header"]', 'STRING') AS CREATED_BY_HEADER,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Created_Datetime_Header"]', 'STRING'),'/Date()/')) AS CREATED_DATETIME_HEADER,
	try_variant_get(JSONFIELD, '$["Updated_By_Header"]', 'STRING') AS UPDATED_BY_HEADER,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Updated_Datetime_Header"]', 'STRING'),'/Date()/')) AS UPDATED_DATETIME_HEADER,
	try_variant_get(JSONFIELD, '$["Sales_Account"]', 'STRING') AS SALES_ACCOUNT,
	try_variant_get(JSONFIELD, '$["End_User"]', 'STRING') AS END_USER,
	try_variant_get(JSONFIELD, '$["FAB"]', 'STRING') AS FAB,
	try_variant_get(JSONFIELD, '$["Sub_BU"]', 'STRING') AS SUB_BU,
	try_variant_get(JSONFIELD, '$["Sales_Category"]', 'STRING') AS SALES_CATEGORY,
	try_variant_get(JSONFIELD, '$["Is_RFTQ"]', 'STRING') AS IS_RFTQ,
	try_variant_get(JSONFIELD, '$["Is_Inquiry"]', 'STRING') AS IS_INQUIRY,
	try_variant_get(JSONFIELD, '$["Is_Date_Refresh_Only"]', 'STRING') AS IS_DATE_REFRESH_ONLY,
	try_variant_get(JSONFIELD, '$["RFTQ_No"]', 'STRING') AS RFTQ_NO,
	try_variant_get(JSONFIELD, '$["Quote_No"]', 'STRING') AS QUOTE_NO,
	try_variant_get(JSONFIELD, '$["Quote_Line_Item_No"]', 'STRING') AS QUOTE_LINE_ITEM_NO,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Inquiry_Received"]', 'STRING'),'/Date()/')) AS INQUIRY_RECEIVED,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["RFTQ_Submitted"]', 'STRING'),'/Date()/')) AS RFTQ_SUBMITTED,
	try_variant_get(JSONFIELD, '$["RFTQ_Initiator"]', 'STRING') AS RFTQ_INITIATOR,
	try_variant_get(JSONFIELD, '$["Factory_Quote_No"]', 'STRING') AS FACTORY_QUOTE_NO,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Factory_Quote_Requested"]', 'STRING'),'/Date()/')) AS FACTORY_QUOTE_REQUESTED,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Factory_Quote_Received"]', 'STRING'),'/Date()/')) AS FACTORY_QUOTE_RECEIVED,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Quote_Submitted"]', 'STRING'),'/Date()/')) AS QUOTE_SUBMITTED,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Quote_Approved1"]', 'STRING'),'/Date()/')) AS QUOTE_APPROVED1,
	try_variant_get(JSONFIELD, '$["Quote_Approved_By1"]', 'STRING') AS QUOTE_APPROVED_BY1,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["TEA_Quote_Approved1"]', 'STRING'),'/Date()/')) AS TEA_QUOTE_APPROVED1,
	try_variant_get(JSONFIELD, '$["TEA_Quote_Approved_By1"]', 'STRING') AS TEA_QUOTE_APPROVED_BY1,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["TEA_Quote_Approved2"]', 'STRING'),'/Date()/')) AS TEA_QUOTE_APPROVED2,
	try_variant_get(JSONFIELD, '$["TEA_Quote_Approved_By2"]', 'STRING') AS TEA_QUOTE_APPROVED_BY2,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["TEA_Quote_Approved3"]', 'STRING'),'/Date()/')) AS TEA_QUOTE_APPROVED3,
	try_variant_get(JSONFIELD, '$["TEA_Quote_Approved_By3"]', 'STRING') AS TEA_QUOTE_APPROVED_BY3,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["TEA_Quote_Approved4"]', 'STRING'),'/Date()/')) AS TEA_QUOTE_APPROVED4,
	try_variant_get(JSONFIELD, '$["TEA_Quote_Approved_By4"]', 'STRING') AS TEA_QUOTE_APPROVED_BY4,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Quote_Approved_Final"]', 'STRING'),'/Date()/')) AS QUOTE_APPROVED_FINAL,
	try_variant_get(JSONFIELD, '$["Quote_Approved_By_Final"]', 'STRING') AS QUOTE_APPROVED_BY_FINAL,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Quote_Issued"]', 'STRING'),'/Date()/')) AS QUOTE_ISSUED,
	try_variant_get(JSONFIELD, '$["Customer_Name"]', 'STRING') AS CUSTOMER_NAME,
	try_variant_get(JSONFIELD, '$["Quote_Priority"]', 'STRING') AS QUOTE_PRIORITY,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Quote_Needed_By"]', 'STRING'),'/Date()/')) AS QUOTE_NEEDED_BY,
	try_variant_get(JSONFIELD, '$["Original_Quote_No"]', 'STRING') AS ORIGINAL_QUOTE_NO,
	try_variant_get(JSONFIELD, '$["Duplicate_Quote_Version"]', 'NUMBER(38,0)') AS DUPLICATE_QUOTE_VERSION,
	try_variant_get(JSONFIELD, '$["Quote_Revision_Version"]', 'NUMBER(38,0)') AS QUOTE_REVISION_VERSION,
	try_variant_get(JSONFIELD, '$["Is_Split_Quote"]', 'STRING') AS IS_SPLIT_QUOTE,
	try_variant_get(JSONFIELD, '$["Original_RFTQ_No"]', 'STRING') AS ORIGINAL_RFTQ_NO,
	try_variant_get(JSONFIELD, '$["RFTQ_Revision_Version"]', 'NUMBER(38,0)') AS RFTQ_REVISION_VERSION,
	try_variant_get(JSONFIELD, '$["End_User_Address"]', 'STRING') AS END_USER_ADDRESS,
	try_variant_get(JSONFIELD, '$["End_User_Zip_Code"]', 'STRING') AS END_USER_ZIP_CODE,
	try_variant_get(JSONFIELD, '$["End_User_Country"]', 'STRING') AS END_USER_COUNTRY,
	try_variant_get(JSONFIELD, '$["Sales_Organization"]', 'STRING') AS SALES_ORGANIZATION,
	try_variant_get(JSONFIELD, '$["Business_Entity"]', 'STRING') AS BUSINESS_ENTITY,
	try_variant_get(JSONFIELD, '$["Quote_Title"]', 'STRING') AS QUOTE_TITLE,
	try_variant_get(JSONFIELD, '$["Project_No"]', 'STRING') AS PROJECT_NO,
	try_variant_get(JSONFIELD, '$["Quote_Currency"]', 'STRING') AS QUOTE_CURRENCY,
	try_variant_get(JSONFIELD, '$["Quote_Amount_JPY"]', 'NUMBER(38,10)') AS QUOTE_AMOUNT_JPY,
	try_variant_get(JSONFIELD, '$["Quote_Amount_USD"]', 'NUMBER(38,10)') AS QUOTE_AMOUNT_USD,
	try_variant_get(JSONFIELD, '$["Product_Lead_Time"]', 'STRING') AS PRODUCT_LEAD_TIME,
	try_variant_get(JSONFIELD, '$["Quote_Payment_Terms"]', 'STRING') AS QUOTE_PAYMENT_TERMS,
	try_variant_get(JSONFIELD, '$["Serial_No"]', 'STRING') AS SERIAL_NO,
	try_variant_get(JSONFIELD, '$["Customer_Tool_ID"]', 'STRING') AS CUSTOMER_TOOL_ID,
	try_variant_get(JSONFIELD, '$["TEA_Sales"]', 'STRING') AS TEA_SALES,
	try_variant_get(JSONFIELD, '$["Quote_Comment"]', 'STRING') AS QUOTE_COMMENT,
	try_variant_get(JSONFIELD, '$["Quote_Approval_Initiated_By"]', 'STRING') AS QUOTE_APPROVAL_INITIATED_BY,
	try_variant_get(JSONFIELD, '$["Is_Active_OPT_Quote"]', 'STRING') AS IS_ACTIVE_OPT_QUOTE,
	try_variant_get(JSONFIELD, '$["Created_By_OPT_Quote"]', 'STRING') AS CREATED_BY_OPT_QUOTE,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Created_Datetime_OPT_Quote"]', 'STRING'),'/Date()/')) AS CREATED_DATETIME_OPT_QUOTE,
	try_variant_get(JSONFIELD, '$["Updated_By_OPT_Quote"]', 'STRING') AS UPDATED_BY_OPT_QUOTE,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Updated_Datetime_OPT_Quote"]', 'STRING'),'/Date()/')) AS UPDATED_DATETIME_OPT_QUOTE,
	try_variant_get(JSONFIELD, '$["PO_No"]', 'STRING') AS PO_NO,
	try_variant_get(JSONFIELD, '$["PO_Line_Item_No"]', 'STRING') AS PO_LINE_ITEM_NO,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["PO_Received"]', 'STRING'),'/Date()/')) AS PO_RECEIVED,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["POC_Issued"]', 'STRING'),'/Date()/')) AS POC_ISSUED,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["CO_Received"]', 'STRING'),'/Date()/')) AS CO_RECEIVED,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Requested_Delivery_Date"]', 'STRING'),'/Date()/')) AS REQUESTED_DELIVERY_DATE,
	try_variant_get(JSONFIELD, '$["PO_Reviewed_By"]', 'STRING') AS PO_REVIEWED_BY,
	try_variant_get(JSONFIELD, '$["PO_Currency"]', 'STRING') AS PO_CURRENCY,
	try_variant_get(JSONFIELD, '$["PO_Amount"]', 'NUMBER(38,10)') AS PO_AMOUNT,
	try_variant_get(JSONFIELD, '$["PO_Incoterms"]', 'STRING') AS PO_INCOTERMS,
	try_variant_get(JSONFIELD, '$["PO_PaymentTerms"]', 'STRING') AS PO_PAYMENTTERMS,
	try_variant_get(JSONFIELD, '$["POC_Comment"]', 'STRING') AS POC_COMMENT,
	try_variant_get(JSONFIELD, '$["Is_Active_OPT_PO"]', 'STRING') AS IS_ACTIVE_OPT_PO,
	try_variant_get(JSONFIELD, '$["Created_By_OPT_PO"]', 'STRING') AS CREATED_BY_OPT_PO,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Created_Datetime_OPT_PO"]', 'STRING'),'/Date()/')) AS CREATED_DATETIME_OPT_PO,
	try_variant_get(JSONFIELD, '$["Updated_By_OPT_PO"]', 'STRING') AS UPDATED_BY_OPT_PO,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Updated_Datetime_OPT_PO"]', 'STRING'),'/Date()/')) AS UPDATED_DATETIME_OPT_PO,
	try_variant_get(JSONFIELD, '$["OA_No"]', 'STRING') AS OA_NO,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["OA_Submitted"]', 'STRING'),'/Date()/')) AS OA_SUBMITTED,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["OA_Approved"]', 'STRING'),'/Date()/')) AS OA_APPROVED,
	try_variant_get(JSONFIELD, '$["OA_Approval_Initiated_By"]', 'STRING') AS OA_APPROVAL_INITIATED_BY,
	try_variant_get(JSONFIELD, '$["OA_Approved_By"]', 'STRING') AS OA_APPROVED_BY,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["POD_Received"]', 'STRING'),'/Date()/')) AS POD_RECEIVED,
	TO_TIMESTAMP_NTZ(TRIM(try_variant_get(JSONFIELD, '$["Record_Closed"]', 'STRING'),'/Date()/')) AS RECORD_CLOSED,
	_FILEDATE,
	_FILENAME
FROM {{ source('OPT', 'ORDER_PROCESS_TRACKING') }}
WHERE _FILEDATE = (SELECT MAX(_FILEDATE) FROM {{ source('OPT', 'ORDER_PROCESS_TRACKING') }})
)
,transform_data as
(
    SELECT
        _Filename AS _Filename
        ,_Filedate AS _Filedate
        ,'{{ invocation_id }}' AS _AUDIT_LOG_ID
        ,SHA2('hash_me', 256) AS _ROW_HASH
        ,ID
        ,OPPORTUNITY_ID
        ,ORIGINAL_OPPORTUNITY_ID
        ,STATUS
        ,TITLE
        ,IS_ACTIVE_HEADER
        ,CREATED_BY_HEADER
        ,CREATED_DATETIME_HEADER
        ,UPDATED_BY_HEADER
        ,UPDATED_DATETIME_HEADER
        ,SALES_ACCOUNT
        ,END_USER
        ,FAB
        ,SUB_BU
        ,SALES_CATEGORY
        ,IS_RFTQ
        ,IS_INQUIRY
        ,IS_DATE_REFRESH_ONLY
        ,RFTQ_NO
        ,QUOTE_NO
        ,QUOTE_LINE_ITEM_NO
        ,INQUIRY_RECEIVED
        ,RFTQ_SUBMITTED
        ,RFTQ_INITIATOR
        ,FACTORY_QUOTE_NO
        ,FACTORY_QUOTE_REQUESTED
        ,FACTORY_QUOTE_RECEIVED
        ,QUOTE_SUBMITTED
        ,QUOTE_APPROVED1
        ,QUOTE_APPROVED_BY1
        ,TEA_QUOTE_APPROVED1
        ,TEA_QUOTE_APPROVED_BY1
        ,TEA_QUOTE_APPROVED2
        ,TEA_QUOTE_APPROVED_BY2
        ,TEA_QUOTE_APPROVED3
        ,TEA_QUOTE_APPROVED_BY3
        ,TEA_QUOTE_APPROVED4
        ,TEA_QUOTE_APPROVED_BY4
        ,QUOTE_APPROVED_FINAL
        ,QUOTE_APPROVED_BY_FINAL
        ,QUOTE_ISSUED
        ,CUSTOMER_NAME
        ,QUOTE_PRIORITY
        ,QUOTE_NEEDED_BY
        ,ORIGINAL_QUOTE_NO
        ,DUPLICATE_QUOTE_VERSION
        ,QUOTE_REVISION_VERSION
        ,IS_SPLIT_QUOTE
        ,ORIGINAL_RFTQ_NO
        ,RFTQ_REVISION_VERSION
        ,END_USER_ADDRESS
        ,END_USER_ZIP_CODE
        ,END_USER_COUNTRY
        ,SALES_ORGANIZATION
        ,BUSINESS_ENTITY
        ,QUOTE_TITLE
        ,PROJECT_NO
        ,QUOTE_CURRENCY
        ,QUOTE_AMOUNT_JPY
        ,QUOTE_AMOUNT_USD
        ,PRODUCT_LEAD_TIME
        ,QUOTE_PAYMENT_TERMS
        ,SERIAL_NO
        ,CUSTOMER_TOOL_ID
        ,TEA_SALES
        ,QUOTE_COMMENT
        ,QUOTE_APPROVAL_INITIATED_BY
        ,IS_ACTIVE_OPT_QUOTE
        ,CREATED_BY_OPT_QUOTE
        ,CREATED_DATETIME_OPT_QUOTE
        ,UPDATED_BY_OPT_QUOTE
        ,UPDATED_DATETIME_OPT_QUOTE
        ,PO_NO
        ,PO_LINE_ITEM_NO
        ,PO_RECEIVED
        ,POC_ISSUED
        ,CO_RECEIVED
        ,REQUESTED_DELIVERY_DATE
        ,PO_REVIEWED_BY
        ,PO_CURRENCY
        ,PO_AMOUNT
        ,PO_INCOTERMS
        ,PO_PAYMENTTERMS
        ,POC_COMMENT
        ,IS_ACTIVE_OPT_PO
        ,CREATED_BY_OPT_PO
        ,CREATED_DATETIME_OPT_PO
        ,UPDATED_BY_OPT_PO
        ,UPDATED_DATETIME_OPT_PO
        ,OA_NO
        ,OA_SUBMITTED
        ,OA_APPROVED
        ,OA_APPROVAL_INITIATED_BY
        ,OA_APPROVED_BY
        ,POD_RECEIVED
        ,RECORD_CLOSED
FROM source_data
)
,type_data as 
(
    SELECT
        _Filename AS _Filename
        ,_Filedate AS _Filedate
        ,_AUDIT_LOG_ID AS _AUDIT_LOG_ID
        ,_ROW_HASH AS _ROW_HASH
        ,ID
        ,OPPORTUNITY_ID
        ,ORIGINAL_OPPORTUNITY_ID
        ,STATUS
        ,TITLE
        ,IS_ACTIVE_HEADER
        ,CREATED_BY_HEADER
        ,CREATED_DATETIME_HEADER
        ,UPDATED_BY_HEADER
        ,UPDATED_DATETIME_HEADER
        ,SALES_ACCOUNT
        ,END_USER
        ,FAB
        ,SUB_BU
        ,SALES_CATEGORY
        ,IS_RFTQ
        ,IS_INQUIRY
        ,IS_DATE_REFRESH_ONLY
        ,RFTQ_NO
        ,QUOTE_NO
        ,QUOTE_LINE_ITEM_NO
        ,INQUIRY_RECEIVED
        ,RFTQ_SUBMITTED
        ,RFTQ_INITIATOR
        ,FACTORY_QUOTE_NO
        ,FACTORY_QUOTE_REQUESTED
        ,FACTORY_QUOTE_RECEIVED
        ,QUOTE_SUBMITTED
        ,QUOTE_APPROVED1
        ,QUOTE_APPROVED_BY1
        ,TEA_QUOTE_APPROVED1
        ,TEA_QUOTE_APPROVED_BY1
        ,TEA_QUOTE_APPROVED2
        ,TEA_QUOTE_APPROVED_BY2
        ,TEA_QUOTE_APPROVED3
        ,TEA_QUOTE_APPROVED_BY3
        ,TEA_QUOTE_APPROVED4
        ,TEA_QUOTE_APPROVED_BY4
        ,QUOTE_APPROVED_FINAL
        ,QUOTE_APPROVED_BY_FINAL
        ,QUOTE_ISSUED
        ,CUSTOMER_NAME
        ,QUOTE_PRIORITY
        ,QUOTE_NEEDED_BY
        ,ORIGINAL_QUOTE_NO
        ,DUPLICATE_QUOTE_VERSION
        ,QUOTE_REVISION_VERSION
        ,IS_SPLIT_QUOTE
        ,ORIGINAL_RFTQ_NO
        ,RFTQ_REVISION_VERSION
        ,END_USER_ADDRESS
        ,END_USER_ZIP_CODE
        ,END_USER_COUNTRY
        ,SALES_ORGANIZATION
        ,BUSINESS_ENTITY
        ,QUOTE_TITLE
        ,PROJECT_NO
        ,QUOTE_CURRENCY
        ,QUOTE_AMOUNT_JPY
        ,QUOTE_AMOUNT_USD
        ,PRODUCT_LEAD_TIME
        ,QUOTE_PAYMENT_TERMS
        ,SERIAL_NO
        ,CUSTOMER_TOOL_ID
        ,TEA_SALES
        ,QUOTE_COMMENT
        ,QUOTE_APPROVAL_INITIATED_BY
        ,IS_ACTIVE_OPT_QUOTE
        ,CREATED_BY_OPT_QUOTE
        ,CREATED_DATETIME_OPT_QUOTE
        ,UPDATED_BY_OPT_QUOTE
        ,UPDATED_DATETIME_OPT_QUOTE
        ,PO_NO
        ,PO_LINE_ITEM_NO
        ,PO_RECEIVED
        ,POC_ISSUED
        ,CO_RECEIVED
        ,REQUESTED_DELIVERY_DATE
        ,PO_REVIEWED_BY
        ,PO_CURRENCY
        ,PO_AMOUNT
        ,PO_INCOTERMS
        ,PO_PAYMENTTERMS
        ,POC_COMMENT
        ,IS_ACTIVE_OPT_PO
        ,CREATED_BY_OPT_PO
        ,CREATED_DATETIME_OPT_PO
        ,UPDATED_BY_OPT_PO
        ,UPDATED_DATETIME_OPT_PO
        ,OA_NO
        ,OA_SUBMITTED
        ,OA_APPROVED
        ,OA_APPROVAL_INITIATED_BY
        ,OA_APPROVED_BY
        ,POD_RECEIVED
        ,RECORD_CLOSED
from transform_data 
)
SELECT * from type_data