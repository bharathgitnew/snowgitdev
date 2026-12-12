{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='ARIBA_PURCHASEORDERHEADER',
    unique_key = ['RealmName',
    'PurchaseOrderIdKey',
    'PurchaseOrderVersionKey']
) }}


with source_data_Direct as
(
    SELECT _FILENAME, _FILEDATE, _UPLOADDATE, JSONFIELD FROM {{ source("ARIBA", "DIRECTORDER") }}
)
, source_data_ERP as
(
    SELECT _FILENAME, _FILEDATE, _UPLOADDATE, JSONFIELD FROM {{ source("ARIBA", "ERPORDER") }}
)
, source_data_FULL as
(
    SELECT _FILENAME, _FILEDATE, _UPLOADDATE, JSONFIELD FROM source_data_Direct
    UNION ALL
    SELECT _FILENAME, _FILEDATE, _UPLOADDATE, JSONFIELD FROM source_data_ERP
)
, source_data as
(
    SELECT
         try_variant_get(JSONFIELD, '$["TimeUpdated"]', 'TIMESTAMP_NTZ') AS LastUpdated
        ,regexp_extract(_FileName, '\\.([^\\.]+)\\.', 1, 1, 'e', 1) AS RealmName
        ,try_variant_get(JSONFIELD, '$["Active"]', 'BOOLEAN') AS Active
        ,try_variant_get(JSONFIELD, '$["AdvancedShipNoticeState"]', 'INTEGER') AS AdvancedShipNoticeState
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountAccepted"]', 'STRING')):Amount::NUMBER(38,10) AS AmountAcceptedAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountAccepted"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS AmountAcceptedAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountAccepted"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS AmountAcceptedApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountAccepted"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS AmountAcceptedConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountAccepted"]', 'STRING')):Currency:UniqueName::STRING AS AmountAcceptedCurrencyCode
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountBilled"]', 'STRING')):Amount::NUMBER(38,10) AS AmountBilledAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountBilled"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS AmountBilledAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountBilled"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS AmountBilledApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountBilled"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS AmountBilledConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountBilled"]', 'STRING')):Currency:UniqueName::STRING AS AmountBilledCurrencyCode
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountCleared"]', 'STRING')):Amount::NUMBER(38,10) AS AmountClearedAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountCleared"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS AmountClearedAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountCleared"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS AmountClearedApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountCleared"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS AmountClearedConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountCleared"]', 'STRING')):Currency:UniqueName::STRING AS AmountClearedCurrencyCode
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountInvoiced"]', 'STRING')):Amount::NUMBER(38,10) AS AmountInvoicedAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountInvoiced"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS AmountInvoicedAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountInvoiced"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS AmountInvoicedApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountInvoiced"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS AmountInvoicedConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountInvoiced"]', 'STRING')):Currency:UniqueName::STRING AS AmountInvoicedCurrencyCode
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountReconciled"]', 'STRING')):Amount::NUMBER(38,10) AS AmountReconciledAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountReconciled"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS AmountReconciledAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountReconciled"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS AmountReconciledApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountReconciled"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS AmountReconciledConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountReconciled"]', 'STRING')):Currency:UniqueName::STRING AS AmountReconciledCurrencyCode
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountRejected"]', 'STRING')):Amount::NUMBER(38,10) AS AmountRejectedAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountRejected"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS AmountRejectedAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountRejected"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS AmountRejectedApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountRejected"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS AmountRejectedConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["AmountRejected"]', 'STRING')):Currency:UniqueName::STRING AS AmountRejectedCurrencyCode
        ,try_variant_get(JSONFIELD, '$["ApprovalRequestsVersion"]', 'INTEGER') AS ApprovalRequestsVersion
        ,try_variant_get(JSONFIELD, '$["ApprovedDate"]', 'TIMESTAMP_NTZ') AS ApprovedDate
        ,try_variant_get(JSONFIELD, '$["ApprovedState"]', 'INTEGER') AS ApprovedState
        --try_variant_get(JSONFIELD, '$["Attachments"]["Attachments"]', 'STRING')
        ,parse_json(try_variant_get(JSONFIELD, '$["ChangedBy"]', 'STRING')):UniqueName::STRING AS ChangedByCode
        ,parse_json(try_variant_get(JSONFIELD, '$["ChargeAmount"]', 'STRING')):Amount::NUMBER(38,10) AS ChargeAmountAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["ChargeAmount"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS ChargeAmountAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["ChargeAmount"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS ChargeAmountApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["ChargeAmount"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS ChargeAmountConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["ChargeAmount"]', 'STRING')):Currency:UniqueName::STRING AS ChargeAmountCurrencyCode
        ,try_variant_get(JSONFIELD, '$["Closed"]', 'INTEGER') AS Closed
        ,parse_json(try_variant_get(JSONFIELD, '$["CompanyCode"]', 'STRING')):UniqueName::STRING AS CompanyCode
        ,parse_json(try_variant_get(JSONFIELD, '$["Conditions"]', 'STRING')):TAndCVersion::INTEGER AS ConditionsVersion
        ,parse_json(try_variant_get(JSONFIELD, '$["Conditions"]', 'STRING')):UniqueName::STRING AS ConditionsCode
        ,try_variant_get(JSONFIELD, '$["CreateDate"]', 'TIMESTAMP_NTZ') AS CreateDate
        ,try_variant_get(JSONFIELD, '$["ExpirationDate"]', 'TIMESTAMP_NTZ') AS ExpirationDate
        ,try_variant_get(JSONFIELD, '$["HoldTillDate"]', 'TIMESTAMP_NTZ') AS HoldTillDate
        ,try_variant_get(JSONFIELD, '$["InitialUniqueName"]', 'STRING') AS InitialUniqueName
        ,try_variant_get(JSONFIELD, '$["InvoicedDate"]', 'TIMESTAMP_NTZ') AS InvoicedDate
        ,try_variant_get(JSONFIELD, '$["InvoicedState"]', 'INTEGER') AS InvoicedState
        ,try_variant_get(JSONFIELD, '$["IsBlanketOrder"]', 'BOOLEAN') AS IsBlanketOrder
        ,try_variant_get(JSONFIELD, '$["IsFromExternalReq"]', 'BOOLEAN') AS IsFromExternalReq
        ,try_variant_get(JSONFIELD, '$["IsServiceOrder"]', 'BOOLEAN') AS IsServiceOrder
        ,try_variant_get(JSONFIELD, '$["LastModified"]', 'TIMESTAMP_NTZ') AS LastModifiedDate
        --MasterAgreement
        ,try_variant_get(JSONFIELD, '$["ManuallyOrdered"]', 'BOOLEAN') AS ManuallyOrdered
        --NextVersion
        ,try_variant_get(JSONFIELD, '$["Name"]', 'STRING') AS Name
        ,try_variant_get(JSONFIELD, '$["NumberBilled"]', 'NUMBER(18,2)') AS NumberBilled
        ,try_variant_get(JSONFIELD, '$["NumberCleared"]', 'NUMBER(18,2)') AS NumberCleared
        ,try_variant_get(JSONFIELD, '$["NumberReceivableLineItems"]', 'INTEGER') AS NumberReceivableLineItems
        ,try_variant_get(JSONFIELD, '$["NumberReceivableOrders"]', 'INTEGER') AS NumberReceivableOrders
        ,try_variant_get(JSONFIELD, '$["OrderConfirmationState"]', 'INTEGER') AS OrderConfirmationState
        ,try_variant_get(JSONFIELD, '$["OrderConfirmationStatusString"]', 'STRING') AS OrderConfirmationStatusString
        ,try_variant_get(JSONFIELD, '$["OrderID"]', 'STRING') AS OrderID
        ,try_variant_get(JSONFIELD, '$["OrderMethodCategory"]', 'STRING') AS OrderMethodCategory
        ,try_variant_get(JSONFIELD, '$["OrderStatusPunchOutDisabled"]', 'BOOLEAN') AS OrderStatusPunchOutDisabled
        ,try_variant_get(JSONFIELD, '$["OrderedDate"]', 'TIMESTAMP_NTZ') AS OrderedDate
        ,try_variant_get(JSONFIELD, '$["OrderedState"]', 'INTEGER') AS OrderedState
        ,try_variant_get(JSONFIELD, '$["OriginatingSystemReferenceID"]', 'STRING') AS OriginatingSystemReferenceID
        ,parse_json(try_variant_get(JSONFIELD, '$["PaymentTerms"]', 'STRING')):UniqueName::STRING AS PaymentTermsCode
        ,try_variant_get(JSONFIELD, '$["PreOrdered"]', 'BOOLEAN') AS PreOrdered
        -- ,parse_json(try_variant_get(JSONFIELD, '$["Preparer"]', 'STRING')):PasswordAdapter::STRING AS PreparerPasswordAdapter
        ,parse_json(try_variant_get(JSONFIELD, '$["Preparer"]', 'STRING')):UniqueName::STRING AS PreparerCode
        ,try_variant_get(JSONFIELD, '$["PreviousApprovalRequestsVersion"]', 'INTEGER') AS PreviousApprovalRequestsVersion
        ,try_variant_get(JSONFIELD, '$["PreviousVersion"]', 'STRING') AS PreviousVersion
        ,try_variant_get(JSONFIELD, '$["ReceivedDate"]', 'TIMESTAMP_NTZ') AS ReceivedDate
        ,try_variant_get(JSONFIELD, '$["ReceivedState"]', 'INTEGER') AS ReceivedState
        ,try_variant_get(JSONFIELD, '$["RejectionReason"]', 'STRING') AS RejectionReason
        ,parse_json(try_variant_get(JSONFIELD, '$["ReportingCurrency"]', 'STRING')):UniqueName::STRING AS ReportingCurrencyCode
        -- ,parse_json(try_variant_get(JSONFIELD, '$["Requester"]', 'STRING')):PasswordAdapter::STRING AS RequesterPasswordAdapter
        ,parse_json(try_variant_get(JSONFIELD, '$["Requester"]', 'STRING')):UniqueName::STRING AS RequesterCode
        ,parse_json(try_variant_get(JSONFIELD, '$["Requisition"]', 'STRING')):UniqueName::STRING AS RequisitionCode
        ,try_variant_get(JSONFIELD, '$["ResubmitDate"]', 'TIMESTAMP_NTZ') AS ResubmitDate
        ,try_variant_get(JSONFIELD, '$["StatusString"]', 'STRING') AS StatusString
        ,try_variant_get(JSONFIELD, '$["SubmitDate"]', 'TIMESTAMP_NTZ') AS SubmitDate
        ,parse_json(try_variant_get(JSONFIELD, '$["Supplier"]', 'STRING')):Name::STRING AS Supplier
        ,parse_json(try_variant_get(JSONFIELD, '$["Supplier"]', 'STRING')):UniqueName::STRING AS SupplierCode
        ,parse_json(try_variant_get(JSONFIELD, '$["SupplierLocation"]', 'STRING')):UniqueName::STRING AS SupplierLocationCode
        -- ,try_variant_get(JSONFIELD, '$["TermsAndConditionsCode"]', 'STRING') AS TermsAndConditionsCode
        -- ,try_variant_get(JSONFIELD, '$["TermsAndConditionsName"]', 'INTEGER') AS TermsAndConditionsName
        ,parse_json(try_variant_get(JSONFIELD, '$["TotalCost"]', 'STRING')):Amount::NUMBER(38,10) AS TotalCostAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["TotalCost"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS TotalCostAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["TotalCost"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS TotalCostApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["TotalCost"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS TotalCostConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["TotalCost"]', 'STRING')):Currency:UniqueName::STRING AS TotalCostCurrencyCode
        ,try_variant_get(JSONFIELD, '$["Type"]', 'STRING') AS TypeOfObject
        ,try_variant_get(JSONFIELD, '$["UniqueName"]', 'STRING') AS UniqueName
        ,try_variant_get(JSONFIELD, '$["UsePOLineNumberForIntegration"]', 'BOOLEAN') AS UsePOLineNumberForIntegration
        ,try_variant_get(JSONFIELD, '$["Version"]', 'INTEGER') AS Version
        ,try_variant_get(JSONFIELD, '$["VersionNumber"]', 'NUMBER(38,10)') AS VersionNumber
        ,try_variant_get(JSONFIELD, '$["cus_BPO"]', 'BOOLEAN') AS CustomField_BPO
        ,try_variant_get(JSONFIELD, '$["cus_BuyerDetails"]', 'STRING') AS CustomField_BuyerDetails
        ,try_variant_get(JSONFIELD, '$["cus_BuyerName"]', 'STRING') AS CustomField_BuyerName
        ,try_variant_get(JSONFIELD, '$["cus_CompanyName"]', 'STRING') AS CustomField_CompanyName
        ,try_variant_get(JSONFIELD, '$["cus_EndDate"]', 'TIMESTAMP_NTZ') AS CustomField_EndDate
        ,try_variant_get(JSONFIELD, '$["cus_IsBPO"]', 'BOOLEAN') AS CustomField_IsBPO
        ,try_variant_get(JSONFIELD, '$["cus_IsBaanSpecific"]', 'BOOLEAN') AS CustomField_IsBaanSpecific
        ,try_variant_get(JSONFIELD, '$["cus_StartDate"]', 'TIMESTAMP_NTZ') AS CustomField_StartDate
        ,try_variant_get(JSONFIELD, '$["cus_UPSNumber"]', 'STRING') AS CustomField_UPSNumber
        FROM source_data_FULL LZData
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY
                                regexp_extract(LZData._FileName, '\\.([^\\.]+)\\.', 1, 1, 'e', 1)
                                ,LZData.try_variant_get(JSONFIELD, '$["UniqueName"]', 'STRING')
                                ,LZData.try_variant_get(JSONFIELD, '$["Version"]', 'INTEGER')
                            ORDER BY try_variant_get(JSONFIELD, '$["TimeUpdated"]', 'TIMESTAMP_NTZ') DESC) )= 1
)
,transform_data as
(
    SELECT
        source_data.LASTUPDATED AS LastUpdated,
        source_data.REALMNAME AS RealmName,
        source_data.UNIQUENAME AS PurchaseOrderIdKey,
        source_data.VERSION AS PurchaseOrderVersionKey,
        source_data.ACTIVE AS Active,
        source_data.ADVANCEDSHIPNOTICESTATE AS AdvancedShipNoticeState,
        source_data.AMOUNTACCEPTEDAMOUNT AS AmountAcceptedAmount,
        source_data.AMOUNTACCEPTEDAMOUNTINREPORTINGCURRENCY AS AmountAcceptedAmountInReportingCurrency,
        source_data.AMOUNTACCEPTEDAPPROXAMOUNTINBASECURRENCY AS AmountAcceptedApproxAmountInBaseCurrency,
        source_data.AMOUNTACCEPTEDCONVERSIONDATE AS AmountAcceptedConversionDate,
        source_data.AMOUNTACCEPTEDCURRENCYCODE AS AmountAcceptedCurrencyCode,
        source_data.AMOUNTBILLEDAMOUNT AS AmountBilledAmount,
        source_data.AMOUNTBILLEDAMOUNTINREPORTINGCURRENCY AS AmountBilledAmountInReportingCurrency,
        source_data.AMOUNTBILLEDAPPROXAMOUNTINBASECURRENCY AS AmountBilledApproxAmountInBaseCurrency,
        source_data.AMOUNTBILLEDCONVERSIONDATE AS AmountBilledConversionDate,
        source_data.AMOUNTBILLEDCURRENCYCODE AS AmountBilledCurrencyCode,
        source_data.AMOUNTCLEAREDAMOUNT AS AmountClearedAmount,
        source_data.AMOUNTCLEAREDAMOUNTINREPORTINGCURRENCY AS AmountClearedAmountInReportingCurrency,
        source_data.AMOUNTCLEAREDAPPROXAMOUNTINBASECURRENCY AS AmountClearedApproxAmountInBaseCurrency,
        source_data.AMOUNTCLEAREDCONVERSIONDATE AS AmountClearedConversionDate,
        source_data.AMOUNTCLEAREDCURRENCYCODE AS AmountClearedCurrencyCode,
        source_data.AMOUNTINVOICEDAMOUNT AS AmountInvoicedAmount,
        source_data.AMOUNTINVOICEDAMOUNTINREPORTINGCURRENCY AS AmountInvoicedAmountInReportingCurrency,
        source_data.AMOUNTINVOICEDAPPROXAMOUNTINBASECURRENCY AS AmountInvoicedApproxAmountInBaseCurrency,
        source_data.AMOUNTINVOICEDCONVERSIONDATE AS AmountInvoicedConversionDate,
        source_data.AMOUNTINVOICEDCURRENCYCODE AS AmountInvoicedCurrencyCode,
        source_data.AMOUNTRECONCILEDAMOUNT AS AmountReconciledAmount,
        source_data.AMOUNTRECONCILEDAMOUNTINREPORTINGCURRENCY AS AmountReconciledAmountInReportingCurrency,
        source_data.AMOUNTRECONCILEDAPPROXAMOUNTINBASECURRENCY AS AmountReconciledApproxAmountInBaseCurrency,
        source_data.AMOUNTRECONCILEDCONVERSIONDATE AS AmountReconciledConversionDate,
        source_data.AMOUNTRECONCILEDCURRENCYCODE AS AmountReconciledCurrencyCode,
        source_data.AMOUNTREJECTEDAMOUNT AS AmountRejectedAmount,
        source_data.AMOUNTREJECTEDAMOUNTINREPORTINGCURRENCY AS AmountRejectedAmountInReportingCurrency,
        source_data.AMOUNTREJECTEDAPPROXAMOUNTINBASECURRENCY AS AmountRejectedApproxAmountInBaseCurrency,
        source_data.AMOUNTREJECTEDCONVERSIONDATE AS AmountRejectedConversionDate,
        source_data.AMOUNTREJECTEDCURRENCYCODE AS AmountRejectedCurrencyCode,
        source_data.APPROVALREQUESTSVERSION AS ApprovalRequestsVersion,
        source_data.APPROVEDDATE AS ApprovedDate,
        source_data.APPROVEDSTATE AS ApprovedState,
        source_data.CHANGEDBYCODE AS ChangedByCode,
        source_data.CHARGEAMOUNTAMOUNT AS ChargeAmountAmount,
        source_data.CHARGEAMOUNTAMOUNTINREPORTINGCURRENCY AS ChargeAmountAmountInReportingCurrency,
        source_data.CHARGEAMOUNTAPPROXAMOUNTINBASECURRENCY AS ChargeAmountApproxAmountInBaseCurrency,
        source_data.CHARGEAMOUNTCONVERSIONDATE AS ChargeAmountConversionDate,
        source_data.CHARGEAMOUNTCURRENCYCODE AS ChargeAmountCurrencyCode,
        source_data.CLOSED AS Closed,
        source_data.COMPANYCODE AS CompanyCode,
        source_data.CONDITIONSVERSION AS ConditionsVersion,
        source_data.CONDITIONSCODE AS ConditionsCode,
        source_data.CREATEDATE AS CreateDate,
        source_data.EXPIRATIONDATE AS ExpirationDate,
        source_data.HOLDTILLDATE AS HoldTillDate,
        source_data.INITIALUNIQUENAME AS InitialUniqueName,
        source_data.INVOICEDDATE AS InvoicedDate,
        source_data.INVOICEDSTATE AS InvoicedState,
        source_data.ISBLANKETORDER AS IsBlanketOrder,
        source_data.ISFROMEXTERNALREQ AS IsFromExternalReq,
        source_data.ISSERVICEORDER AS IsServiceOrder,
        source_data.LASTMODIFIEDDATE AS LastModifiedDate,
        source_data.MANUALLYORDERED AS ManuallyOrdered,
        source_data.NAME AS Name,
        source_data.NUMBERBILLED AS NumberBilled,
        source_data.NUMBERCLEARED AS NumberCleared,
        source_data.NUMBERRECEIVABLELINEITEMS AS NumberReceivableLineItems,
        source_data.NUMBERRECEIVABLEORDERS AS NumberReceivableOrders,
        source_data.ORDERCONFIRMATIONSTATE AS OrderConfirmationState,
        source_data.ORDERCONFIRMATIONSTATUSSTRING AS OrderConfirmationStatusString,
        source_data.ORDERID AS OrderId,
        source_data.ORDERMETHODCATEGORY AS OrderMethodCategory,
        source_data.ORDERSTATUSPUNCHOUTDISABLED AS OrderStatusPunchOutDisabled,
        source_data.ORDEREDDATE AS OrderedDate,
        source_data.ORDEREDSTATE AS OrderedState,
        source_data.ORIGINATINGSYSTEMREFERENCEID AS OriginatingSystemReferenceId,
        source_data.PAYMENTTERMSCODE AS PaymentTermsCode,
        source_data.PREORDERED AS PreOrdered,
        source_data.PREPARERCODE AS PreparerCode,
        source_data.PREVIOUSAPPROVALREQUESTSVERSION AS PreviousApprovalRequestsVersion,
        source_data.PREVIOUSVERSION AS PreviousVersion,
        source_data.RECEIVEDDATE AS ReceivedDate,
        source_data.RECEIVEDSTATE AS ReceivedState,
        source_data.REJECTIONREASON AS RejectionReason,
        source_data.REPORTINGCURRENCYCODE AS ReportingCurrencyCode,
        source_data.REQUESTERCODE AS RequesterCode,
        source_data.REQUISITIONCODE AS RequisitionCode,
        source_data.RESUBMITDATE AS ResubmitDate,
        source_data.STATUSSTRING AS StatusString,
        source_data.SUBMITDATE AS SubmitDate,
        source_data.SUPPLIER AS Supplier,
        source_data.SUPPLIERCODE AS SupplierCode,
        source_data.SUPPLIERLOCATIONCODE AS SupplierLocationCode,
        source_data.TOTALCOSTAMOUNT AS TotalCostAmount,
        source_data.TOTALCOSTAMOUNTINREPORTINGCURRENCY AS TotalCostAmountInReportingCurrency,
        source_data.TOTALCOSTAPPROXAMOUNTINBASECURRENCY AS TotalCostApproxAmountInBaseCurrency,
        source_data.TOTALCOSTCONVERSIONDATE AS TotalCostConversionDate,
        source_data.TOTALCOSTCURRENCYCODE AS TotalCostCurrencyCode,
        source_data.TYPEOFOBJECT AS TypeofObject,
        source_data.UNIQUENAME AS UniqueName,
        source_data.USEPOLINENUMBERFORINTEGRATION AS UsePOLineNumberForIntegration,
        source_data.VERSION AS Version,
        source_data.VERSIONNUMBER AS VersionNumber,
        source_data.CUSTOMFIELD_BPO AS CustomField_BPO,
        source_data.CUSTOMFIELD_BUYERDETAILS AS CustomField_BuyerDetails,
        source_data.CUSTOMFIELD_BUYERNAME AS CustomField_BuyerName,
        source_data.CUSTOMFIELD_COMPANYNAME AS CustomField_CompanyName,
        source_data.CUSTOMFIELD_ENDDATE AS CustomField_EndDate,
        source_data.CUSTOMFIELD_ISBPO AS CustomField_IsBPO,
        source_data.CUSTOMFIELD_ISBAANSPECIFIC AS CustomField_IsBaanSpecific,
        source_data.CUSTOMFIELD_STARTDATE AS CustomField_StartDate,
        source_data.CUSTOMFIELD_UPSNUMBER AS CustomField_UPSNumber,
        'No' AS IsHistorical,
        '{{ invocation_id }}' AS AUDIT_LOG_ID,
        SHA2('hash_me', 256) as _ROW_HASH -- Adds column to table on full refresh.
        FROM source_data
        )
,type_data as
(
    select
        cast(LASTUPDATED as TIMESTAMP_NTZ) as LASTUPDATED,
        cast(REALMNAME as VARCHAR(16777126)) as REALMNAME,
        cast(ACTIVE as BOOLEAN) as ACTIVE,
        cast(ADVANCEDSHIPNOTICESTATE as NUMBER(38,0)) as ADVANCEDSHIPNOTICESTATE,
        cast(AMOUNTACCEPTEDAMOUNT as NUMBER(38,10)) as AMOUNTACCEPTEDAMOUNT,
        cast(AMOUNTACCEPTEDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTACCEPTEDAMOUNTINREPORTINGCURRENCY,
        cast(AMOUNTACCEPTEDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTACCEPTEDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTACCEPTEDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTACCEPTEDCONVERSIONDATE,
        cast(AMOUNTACCEPTEDCURRENCYCODE as VARCHAR(16777126)) as AMOUNTACCEPTEDCURRENCYCODE,
        cast(AMOUNTBILLEDAMOUNT as NUMBER(38,10)) as AMOUNTBILLEDAMOUNT,
        cast(AMOUNTBILLEDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTBILLEDAMOUNTINREPORTINGCURRENCY,
        cast(AMOUNTBILLEDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTBILLEDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTBILLEDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTBILLEDCONVERSIONDATE,
        cast(AMOUNTBILLEDCURRENCYCODE as VARCHAR(16777126)) as AMOUNTBILLEDCURRENCYCODE,
        cast(AMOUNTCLEAREDAMOUNT as NUMBER(38,10)) as AMOUNTCLEAREDAMOUNT,
        cast(AMOUNTCLEAREDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTCLEAREDAMOUNTINREPORTINGCURRENCY,
        cast(AMOUNTCLEAREDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTCLEAREDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTCLEAREDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTCLEAREDCONVERSIONDATE,
        cast(AMOUNTCLEAREDCURRENCYCODE as VARCHAR(16777126)) as AMOUNTCLEAREDCURRENCYCODE,
        cast(AMOUNTINVOICEDAMOUNT as NUMBER(38,10)) as AMOUNTINVOICEDAMOUNT,
        cast(AMOUNTINVOICEDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTINVOICEDAMOUNTINREPORTINGCURRENCY,
        cast(AMOUNTINVOICEDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTINVOICEDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTINVOICEDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTINVOICEDCONVERSIONDATE,
        cast(AMOUNTINVOICEDCURRENCYCODE as VARCHAR(16777126)) as AMOUNTINVOICEDCURRENCYCODE,
        cast(AMOUNTRECONCILEDAMOUNT as NUMBER(38,10)) as AMOUNTRECONCILEDAMOUNT,
        cast(AMOUNTRECONCILEDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTRECONCILEDAMOUNTINREPORTINGCURRENCY,
        cast(AMOUNTRECONCILEDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTRECONCILEDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTRECONCILEDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTRECONCILEDCONVERSIONDATE,
        cast(AMOUNTRECONCILEDCURRENCYCODE as VARCHAR(16777126)) as AMOUNTRECONCILEDCURRENCYCODE,
        cast(AMOUNTREJECTEDAMOUNT as NUMBER(38,10)) as AMOUNTREJECTEDAMOUNT,
        cast(AMOUNTREJECTEDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTREJECTEDAMOUNTINREPORTINGCURRENCY,
        cast(AMOUNTREJECTEDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTREJECTEDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTREJECTEDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTREJECTEDCONVERSIONDATE,
        cast(AMOUNTREJECTEDCURRENCYCODE as VARCHAR(16777126)) as AMOUNTREJECTEDCURRENCYCODE,
        cast(APPROVALREQUESTSVERSION as NUMBER(38,0)) as APPROVALREQUESTSVERSION,
        cast(APPROVEDDATE as TIMESTAMP_NTZ) as APPROVEDDATE,
        cast(APPROVEDSTATE as NUMBER(38,0)) as APPROVEDSTATE,
        cast(CHANGEDBYCODE as VARCHAR(16777126)) as CHANGEDBYCODE,
        cast(CHARGEAMOUNTAMOUNT as NUMBER(38,10)) as CHARGEAMOUNTAMOUNT,
        cast(CHARGEAMOUNTAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as CHARGEAMOUNTAMOUNTINREPORTINGCURRENCY,
        cast(CHARGEAMOUNTAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as CHARGEAMOUNTAPPROXAMOUNTINBASECURRENCY,
        cast(CHARGEAMOUNTCONVERSIONDATE as TIMESTAMP_NTZ) as CHARGEAMOUNTCONVERSIONDATE,
        cast(CHARGEAMOUNTCURRENCYCODE as VARCHAR(16777126)) as CHARGEAMOUNTCURRENCYCODE,
        cast(CLOSED as NUMBER(38,0)) as CLOSED,
        cast(COMPANYCODE as VARCHAR(16777126)) as COMPANYCODE,
        cast(CONDITIONSVERSION as NUMBER(38,0)) as CONDITIONSVERSION,
        cast(CONDITIONSCODE as VARCHAR(16777126)) as CONDITIONSCODE,
        cast(CREATEDATE as TIMESTAMP_NTZ) as CREATEDATE,
        cast(EXPIRATIONDATE as TIMESTAMP_NTZ) as EXPIRATIONDATE,
        cast(HOLDTILLDATE as TIMESTAMP_NTZ) as HOLDTILLDATE,
        cast(INITIALUNIQUENAME as VARCHAR(16777126)) as INITIALUNIQUENAME,
        cast(INVOICEDDATE as TIMESTAMP_NTZ) as INVOICEDDATE,
        cast(INVOICEDSTATE as NUMBER(38,0)) as INVOICEDSTATE,
        cast(ISBLANKETORDER as BOOLEAN) as ISBLANKETORDER,
        cast(ISFROMEXTERNALREQ as BOOLEAN) as ISFROMEXTERNALREQ,
        cast(ISSERVICEORDER as BOOLEAN) as ISSERVICEORDER,
        cast(LASTMODIFIEDDATE as TIMESTAMP_NTZ) as LASTMODIFIEDDATE,
        cast(MANUALLYORDERED as BOOLEAN) as MANUALLYORDERED,
        cast(NAME as VARCHAR(16777126)) as NAME,
        cast(NUMBERBILLED as NUMBER(38,10)) as NUMBERBILLED,
        cast(NUMBERCLEARED as NUMBER(38,10)) as NUMBERCLEARED,
        cast(NUMBERRECEIVABLELINEITEMS as NUMBER(38,0)) as NUMBERRECEIVABLELINEITEMS,
        cast(NUMBERRECEIVABLEORDERS as NUMBER(38,0)) as NUMBERRECEIVABLEORDERS,
        cast(ORDERCONFIRMATIONSTATE as NUMBER(38,0)) as ORDERCONFIRMATIONSTATE,
        cast(ORDERCONFIRMATIONSTATUSSTRING as VARCHAR(16777126)) as ORDERCONFIRMATIONSTATUSSTRING,
        cast(ORDERID as VARCHAR(16777126)) as ORDERID,
        cast(ORDERMETHODCATEGORY as VARCHAR(16777126)) as ORDERMETHODCATEGORY,
        cast(ORDERSTATUSPUNCHOUTDISABLED as BOOLEAN) as ORDERSTATUSPUNCHOUTDISABLED,
        cast(ORDEREDDATE as TIMESTAMP_NTZ) as ORDEREDDATE,
        cast(ORDEREDSTATE as NUMBER(38,0)) as ORDEREDSTATE,
        cast(ORIGINATINGSYSTEMREFERENCEID as VARCHAR(16777126)) as ORIGINATINGSYSTEMREFERENCEID,
        cast(PAYMENTTERMSCODE as VARCHAR(16777126)) as PAYMENTTERMSCODE,
        cast(PREORDERED as BOOLEAN) as PREORDERED,
        cast(PREPARERCODE as VARCHAR(16777126)) as PREPARERCODE,
        cast(PREVIOUSAPPROVALREQUESTSVERSION as NUMBER(38,0)) as PREVIOUSAPPROVALREQUESTSVERSION,
        cast(PREVIOUSVERSION as VARCHAR(16777126)) as PREVIOUSVERSION,
        cast(RECEIVEDDATE as TIMESTAMP_NTZ) as RECEIVEDDATE,
        cast(RECEIVEDSTATE as NUMBER(38,0)) as RECEIVEDSTATE,
        cast(REJECTIONREASON as VARCHAR(16777126)) as REJECTIONREASON,
        cast(REPORTINGCURRENCYCODE as VARCHAR(16777126)) as REPORTINGCURRENCYCODE,
        cast(REQUESTERCODE as VARCHAR(16777126)) as REQUESTERCODE,
        cast(REQUISITIONCODE as VARCHAR(16777126)) as REQUISITIONCODE,
        cast(RESUBMITDATE as TIMESTAMP_NTZ) as RESUBMITDATE,
        cast(STATUSSTRING as VARCHAR(16777126)) as STATUSSTRING,
        cast(SUBMITDATE as TIMESTAMP_NTZ) as SUBMITDATE,
        cast(SUPPLIER as VARCHAR(16777126)) as SUPPLIER,
        cast(SUPPLIERCODE as VARCHAR(16777126)) as SUPPLIERCODE,
        cast(SUPPLIERLOCATIONCODE as VARCHAR(16777126)) as SUPPLIERLOCATIONCODE,
        cast(TOTALCOSTAMOUNT as NUMBER(38,10)) as TOTALCOSTAMOUNT,
        cast(TOTALCOSTAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as TOTALCOSTAMOUNTINREPORTINGCURRENCY,
        cast(TOTALCOSTAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as TOTALCOSTAPPROXAMOUNTINBASECURRENCY,
        cast(TOTALCOSTCONVERSIONDATE as TIMESTAMP_NTZ) as TOTALCOSTCONVERSIONDATE,
        cast(TOTALCOSTCURRENCYCODE as VARCHAR(16777126)) as TOTALCOSTCURRENCYCODE,
        cast(TYPEOFOBJECT as VARCHAR(16777126)) as TYPEOFOBJECT,
        cast(UNIQUENAME as VARCHAR(16777126)) as UNIQUENAME,
        cast(USEPOLINENUMBERFORINTEGRATION as BOOLEAN) as USEPOLINENUMBERFORINTEGRATION,
        cast(VERSION as NUMBER(38,0)) as VERSION,
        cast(VERSIONNUMBER as NUMBER(38,0)) as VERSIONNUMBER,
        cast(CUSTOMFIELD_BPO as BOOLEAN) as CUSTOMFIELD_BPO,
        cast(CUSTOMFIELD_BUYERDETAILS as VARCHAR(16777126)) as CUSTOMFIELD_BUYERDETAILS,
        cast(CUSTOMFIELD_BUYERNAME as VARCHAR(16777126)) as CUSTOMFIELD_BUYERNAME,
        cast(CUSTOMFIELD_COMPANYNAME as VARCHAR(16777126)) as CUSTOMFIELD_COMPANYNAME,
        cast(CUSTOMFIELD_ENDDATE as TIMESTAMP_NTZ) as CUSTOMFIELD_ENDDATE,
        cast(CUSTOMFIELD_ISBPO as BOOLEAN) as CUSTOMFIELD_ISBPO,
        cast(CUSTOMFIELD_ISBAANSPECIFIC as BOOLEAN) as CUSTOMFIELD_ISBAANSPECIFIC,
        cast(CUSTOMFIELD_STARTDATE as TIMESTAMP_NTZ) as CUSTOMFIELD_STARTDATE,
        cast(CUSTOMFIELD_UPSNUMBER as VARCHAR(16777126)) as CUSTOMFIELD_UPSNUMBER,
        cast(PurchaseOrderIDKEY as VARCHAR(16777216)) as PurchaseOrderIDKEY,
        cast(PurchaseOrderVERSIONKEY as NUMBER(38,0)) as PurchaseOrderVERSIONKEY,
        cast(ISHISTORICAL as VARCHAR(16777216)) as ISHISTORICAL,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH
    from transform_data
    )
select distinct * from type_data