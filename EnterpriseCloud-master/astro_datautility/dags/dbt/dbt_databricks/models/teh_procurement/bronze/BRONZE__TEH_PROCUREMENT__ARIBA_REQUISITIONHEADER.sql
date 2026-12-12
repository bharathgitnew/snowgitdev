{{ config(
    materialized='tel_incremental',
    incremental_strategy='merge',
    alias='ARIBA_REQUISITIONHEADER',
    unique_key = ['RealmName',
    'RequisitionIDKey',
    'RequisitionVersionKey']
) }}


with source_data as
(
    SELECT
        regexp_extract(_FileName, '\\.([^\\.]+)\\.', 1, 1, 'e', 1) AS RealmName
        ,try_variant_get(JSONFIELD, '$["Active"]', 'BOOLEAN') AS Active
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
        ,try_variant_get(JSONFIELD, '$["AreOrdersStuck"]', 'BOOLEAN') AS AreOrdersStuck
        ,parse_json(try_variant_get(JSONFIELD, '$["BlanketOrder"]', 'STRING')):UniqueName::STRING AS BlanketOrderCode
        ,try_variant_get(JSONFIELD, '$["BlanketOrderId"]', 'STRING') AS BlanketOrderId
        ,try_variant_get(JSONFIELD, '$["BudgetCheckStatus"]', 'INTEGER') AS BudgetCheckStatus
        ,try_variant_get(JSONFIELD, '$["BudgetCheckStatusMessage"]', 'STRING') AS BudgetCheckStatusMessage
        ,try_variant_get(JSONFIELD, '$["BudgetRefId"]', 'STRING') AS BudgetRefId
        ,parse_json(try_variant_get(JSONFIELD, '$["ChangedBy"]', 'STRING')):UniqueName::STRING AS ChangedByCode
        ,parse_json(try_variant_get(JSONFIELD, '$["ChargeAmount"]', 'STRING')):Amount::NUMBER(38,10) AS ChargeAmountAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["ChargeAmount"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS ChargeAmountAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["ChargeAmount"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS ChargeAmountApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["ChargeAmount"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS ChargeAmountConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["ChargeAmount"]', 'STRING')):Currency:UniqueName::STRING AS ChargeAmountCurrencyCode
        ,parse_json(try_variant_get(JSONFIELD, '$["CollaborationState"]', 'STRING')):CancelReason:UniqueName::STRING AS CollaborationStateCancelReasonCode
        ,parse_json(try_variant_get(JSONFIELD, '$["CollaborationState"]', 'STRING')):Mode::INTEGER AS CollaborationStateMode
        ,parse_json(try_variant_get(JSONFIELD, '$["CollaborationState"]', 'STRING')):Order:UniqueName::STRING AS CollaborationStateOrderCode
        ,parse_json(try_variant_get(JSONFIELD, '$["CollaborationState"]', 'STRING')):Reason:UniqueName::STRING AS CollaborationStateReasonCode
        ,parse_json(try_variant_get(JSONFIELD, '$["CollaborationState"]', 'STRING')):State::INTEGER AS CollaborationStateState
        ,parse_json(try_variant_get(JSONFIELD, '$["CollaborationState"]', 'STRING')):Supplier:UniqueName::STRING AS CollaborationStateSupplierCode
        ,parse_json(try_variant_get(JSONFIELD, '$["CompanyCode"]', 'STRING')):UniqueName::STRING AS CompanyCodeCode
        ,try_variant_get(JSONFIELD, '$["CreateDate"]', 'TIMESTAMP_NTZ') AS CreateDate
        ,parse_json(try_variant_get(JSONFIELD, '$["CustomCatalogPurchaseOrg"]', 'STRING')):UniqueName::STRING AS CustomCatalogPurchaseOrgCode
        ,parse_json(try_variant_get(JSONFIELD, '$["DiscountAmount"]', 'STRING')):Amount::NUMBER(38,10) AS DiscountAmountAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["DiscountAmount"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS DiscountAmountAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["DiscountAmount"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS DiscountAmountApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["DiscountAmount"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS DiscountAmountConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["DiscountAmount"]', 'STRING')):CurrencyUniqueName::STRING AS DiscountAmountCurrencyCode
        ,parse_json(try_variant_get(JSONFIELD, '$["ERPRequisitionId"]', 'STRING')):UniqueName::STRING AS ERPRequisitionIdCode
        ,try_variant_get(JSONFIELD, '$["ExternalReqId"]', 'STRING') AS ExternalReqId
        ,try_variant_get(JSONFIELD, '$["ExternalReqUrl"]', 'STRING') AS ExternalReqUrl
        ,try_variant_get(JSONFIELD, '$["ExternalSourcingId"]', 'STRING') AS ExternalSourcingId
        ,try_variant_get(JSONFIELD, '$["HoldTillDate"]', 'TIMESTAMP_NTZ') AS HoldTillDate
        ,try_variant_get(JSONFIELD, '$["InitialUniqueName"]', 'STRING') AS InitialUniqueName
        ,try_variant_get(JSONFIELD, '$["InvoicedDate"]', 'TIMESTAMP_NTZ') AS InvoicedDate
        ,try_variant_get(JSONFIELD, '$["IsExternalReq"]', 'BOOLEAN') AS IsExternalReq
        ,try_variant_get(JSONFIELD, '$["IsForcast"]', 'BOOLEAN') AS IsForcast
        ,try_variant_get(JSONFIELD, '$["IsServiceOrder"]', 'BOOLEAN') AS IsServiceOrder
        ,try_variant_get(JSONFIELD, '$["IsServiceRequisition"]', 'BOOLEAN') AS IsServiceRequisition
        ,try_variant_get(JSONFIELD, '$["LastCheckDate"]', 'TIMESTAMP_NTZ') AS LastCheckDate
        ,try_variant_get(JSONFIELD, '$["LastModifiedDate"]', 'TIMESTAMP_NTZ') AS LastModifiedDate
        ,try_variant_get(JSONFIELD, '$["Name"]', 'STRING') AS Name
        ,try_variant_get(JSONFIELD, '$["NextVersion"]', 'STRING') AS NextVersion
        ,try_variant_get(JSONFIELD, '$["NumberBilled"]', 'NUMBER(38,10)') AS NumberBilled
        ,try_variant_get(JSONFIELD, '$["NumberCleared"]', 'NUMBER(38,10)') AS NumberCleared
        ,try_variant_get(JSONFIELD, '$["NumberReceivableOrders"]', 'INTEGER') AS NumberReceivableOrders
        ,try_variant_get(JSONFIELD, '$["ObjectType"]', 'STRING') AS ObjectType
        ,try_variant_get(JSONFIELD, '$["OrderedDate"]', 'TIMESTAMP_NTZ') AS OrderedDate
        ,try_variant_get(JSONFIELD, '$["OrderedState"]', 'INTEGER') AS OrderedState
        ,try_variant_get(JSONFIELD, '$["OriginatingSystem"]', 'STRING') AS OriginatingSystem
        ,try_variant_get(JSONFIELD, '$["OriginatingSystemReferenceId"]', 'STRING') AS OriginatingSystemReferenceId
        ,parse_json(try_variant_get(JSONFIELD, '$["PaymentTerms"]', 'STRING')):UniqueName::STRING AS PaymentTermsCode
        ,parse_json(try_variant_get(JSONFIELD, '$["PreCollaborationTotalCost"]', 'STRING')):Amount::NUMBER(38,10) AS PreCollaborationTotalCostAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["PreCollaborationTotalCost"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS PreCollaborationTotalCostAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["PreCollaborationTotalCost"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS PreCollaborationTotalCostApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["PreCollaborationTotalCost"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS PreCollaborationTotalCostConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["PreCollaborationTotalCost"]', 'STRING')):Currency:UniqueName::STRING AS PreCollaborationTotalCostCurrencyCode
        ,parse_json(try_variant_get(JSONFIELD, '$["Preparer"]', 'STRING')):UniqueName::STRING AS PreparerCode
        ,try_variant_get(JSONFIELD, '$["PreviousApprovalRequestsVersion"]', 'INTEGER') AS PreviousApprovalRequestsVersion
        ,try_variant_get(JSONFIELD, '$["PreviousVersion"]', 'STRING') AS PreviousVersion
        ,parse_json(try_variant_get(JSONFIELD, '$["ProcurementUnit"]', 'STRING')):UniqueName::STRING AS ProcurementUnitCode
        ,try_variant_get(JSONFIELD, '$["ProjectId"]', 'STRING') AS ProjectId
        ,try_variant_get(JSONFIELD, '$["ProjectTitle"]', 'STRING') AS ProjectTitle
        ,parse_json(try_variant_get(JSONFIELD, '$["RealTimeBudgetResponse"]', 'STRING')):UniqueName::STRING AS RealTimeBudgetResponseCode
        ,try_variant_get(JSONFIELD, '$["ReceivedDate"]', 'TIMESTAMP_NTZ') AS ReceivedDate
        ,try_variant_get(JSONFIELD, '$["ReceivedState"]', 'INTEGER') AS ReceivedState
        ,parse_json(try_variant_get(JSONFIELD, '$["ReportingCurrency"]', 'STRING')):UniqueName::STRING AS ReportingCurrencyCode
        ,parse_json(try_variant_get(JSONFIELD, '$["Requester"]', 'STRING')):UniqueName::STRING AS RequesterCode
        ,try_variant_get(JSONFIELD, '$["ResubmitDate"]', 'TIMESTAMP_NTZ') AS ResubmitDate
        ,try_variant_get(JSONFIELD, '$["SentDate"]', 'TIMESTAMP_NTZ') AS SentDate
        ,try_variant_get(JSONFIELD, '$["SourcingStatus"]', 'INTEGER') AS SourcingStatus
        ,try_variant_get(JSONFIELD, '$["SourcingStatusMessage"]', 'STRING') AS SourcingStatusMessage
        ,try_variant_get(JSONFIELD, '$["SourcingStatusString"]', 'STRING') AS SourcingStatusString
        ,try_variant_get(JSONFIELD, '$["StatusString"]', 'STRING') AS StatusString
        ,try_variant_get(JSONFIELD, '$["SubmitDate"]', 'TIMESTAMP_NTZ') AS SubmitDate
        ,parse_json(try_variant_get(JSONFIELD, '$["Supplier"]', 'STRING')):UniqueName::STRING AS SupplierCode
        ,parse_json(try_variant_get(JSONFIELD, '$["TaxAmount"]', 'STRING')):Amount::NUMBER(38,10) AS TaxAmountAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["TaxAmount"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS TaxAmountAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["TaxAmount"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS TaxAmountApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["TaxAmount"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS TaxAmountConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["TaxAmount"]', 'STRING')):CurrencyUniqueName::STRING AS TaxAmountCurrencyCode
        ,try_variant_get(JSONFIELD, '$["TimeCreated"]', 'TIMESTAMP_NTZ') AS TimeCreated
        ,try_variant_get(JSONFIELD, '$["TimeUpdated"]', 'TIMESTAMP_NTZ') AS TimeUpdated
        ,parse_json(try_variant_get(JSONFIELD, '$["TotalCost"]', 'STRING')):Amount::NUMBER(38,10) AS TotalCostAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["TotalCost"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS TotalCostAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["TotalCost"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS TotalCostApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["TotalCost"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS TotalCostConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["TotalCost"]', 'STRING')):Currency:UniqueName::STRING AS TotalCostCurrencyCode
        ,try_variant_get(JSONFIELD, '$["UniqueName"]', 'STRING') AS UniqueName
        ,parse_json(try_variant_get(JSONFIELD, '$["VATAmount"]', 'STRING')):Amount::NUMBER(38,10) AS VATAmountAmount
        ,parse_json(try_variant_get(JSONFIELD, '$["VATAmount"]', 'STRING')):AmountInReportingCurrency::NUMBER(38,10) AS VATAmountAmountInReportingCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["VATAmount"]', 'STRING')):ApproxAmountInBaseCurrency::NUMBER(38,10) AS VATAmountApproxAmountInBaseCurrency
        ,parse_json(try_variant_get(JSONFIELD, '$["VATAmount"]', 'STRING')):ConversionDate::TIMESTAMP_NTZ AS VATAmountConversionDate
        ,parse_json(try_variant_get(JSONFIELD, '$["VATAmount"]', 'STRING')):CurrencyUniqueName::STRING AS VATAmountCurrencyCode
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
        FROM {{ source("ARIBA", "REQUISITION") }} LZData
        QUALIFY (ROW_NUMBER() OVER (PARTITION BY
                                regexp_extract(LZData._FileName, '\\.([^\\.]+)\\.', 1, 1, 'e', 1)
                                ,LZData.try_variant_get(JSONFIELD, '$["UniqueName"]', 'STRING')
                                ,LZData.try_variant_get(JSONFIELD, '$["Version"]', 'INTEGER')
                            ORDER BY try_variant_get(JSONFIELD, '$["TimeUpdated"]', 'TIMESTAMP_NTZ') DESC) )= 1
        )
,transform_data as
(
    SELECT
        source_data.TIMEUPDATED AS LastUpdated,
        source_data.REALMNAME AS RealmName,
        source_data.UNIQUENAME AS RequisitionIDKey,
        source_data.VERSION AS RequisitionVersionKey,
        source_data.ACTIVE AS Active,
        source_data.AMOUNTACCEPTEDAMOUNT AS AmountAcceptedAmount,
        source_data.AMOUNTACCEPTEDAPPROXAMOUNTINBASECURRENCY AS AmountAcceptedApproxAmountInBaseCurrency,
        source_data.AMOUNTACCEPTEDCONVERSIONDATE AS AmountAcceptedConversionDate,
        source_data.AMOUNTACCEPTEDCURRENCYCODE AS AmountAcceptedCurrencyCode,
        source_data.AMOUNTACCEPTEDAMOUNTINREPORTINGCURRENCY AS AmountAcceptedAmountInReportingCurrency,
        source_data.AMOUNTBILLEDAMOUNT AS AmountBilledAmount,
        source_data.AMOUNTBILLEDAPPROXAMOUNTINBASECURRENCY AS AmountBilledApproxAmountInBaseCurrency,
        source_data.AMOUNTBILLEDCONVERSIONDATE AS AmountBilledConversionDate,
        source_data.AMOUNTBILLEDCURRENCYCODE AS AmountBilledCurrencyCode,
        source_data.AMOUNTBILLEDAMOUNTINREPORTINGCURRENCY AS AmountBilledAmountInReportingCurrency,
        source_data.AMOUNTCLEAREDAMOUNT AS AmountClearedAmount,
        source_data.AMOUNTCLEAREDAPPROXAMOUNTINBASECURRENCY AS AmountClearedApproxAmountInBaseCurrency,
        source_data.AMOUNTCLEAREDCONVERSIONDATE AS AmountClearedConversionDate,
        source_data.AMOUNTCLEAREDCURRENCYCODE AS AmountClearedCurrencyCode,
        source_data.AMOUNTCLEAREDAMOUNTINREPORTINGCURRENCY AS AmountClearedAmountInReportingCurrency,
        source_data.AMOUNTINVOICEDAMOUNT AS AmountInvoicedAmount,
        source_data.AMOUNTINVOICEDAPPROXAMOUNTINBASECURRENCY AS AmountInvoicedApproxAmountInBaseCurrency,
        source_data.AMOUNTINVOICEDCONVERSIONDATE AS AmountInvoicedConversionDate,
        source_data.AMOUNTINVOICEDCURRENCYCODE AS AmountInvoicedCurrencyCode,
        source_data.AMOUNTINVOICEDAMOUNTINREPORTINGCURRENCY AS AmountInvoicedAmountInReportingCurrency,
        source_data.AMOUNTRECONCILEDAMOUNT AS AmountReconciledAmount,
        source_data.AMOUNTRECONCILEDAPPROXAMOUNTINBASECURRENCY AS AmountReconciledApproxAmountInBaseCurrency,
        source_data.AMOUNTRECONCILEDCONVERSIONDATE AS AmountReconciledConversionDate,
        source_data.AMOUNTRECONCILEDCURRENCYCODE AS AmountReconciledCurrencyCode,
        source_data.AMOUNTRECONCILEDAMOUNTINREPORTINGCURRENCY AS AmountReconciledAmountInReportingCurrency,
        source_data.AMOUNTREJECTEDAMOUNT AS AmountRejectedAmount,
        source_data.AMOUNTREJECTEDAPPROXAMOUNTINBASECURRENCY AS AmountRejectedApproxAmountInBaseCurrency,
        source_data.AMOUNTREJECTEDCONVERSIONDATE AS AmountRejectedConversionDate,
        source_data.AMOUNTREJECTEDCURRENCYCODE AS AmountRejectedCurrencyCode,
        source_data.AMOUNTREJECTEDAMOUNTINREPORTINGCURRENCY AS AmountRejectedAmountInReportingCurrency,
        source_data.APPROVALREQUESTSVERSION AS ApprovalRequestsVersion,
        source_data.APPROVEDDATE AS ApprovedDate,
        source_data.APPROVEDSTATE AS ApprovedState,
        source_data.AREORDERSSTUCK AS AreOrdersStuck,
        source_data.BLANKETORDERID AS BlanketOrderId,
        source_data.BLANKETORDERCODE AS BlanketOrderCode,
        source_data.BUDGETCHECKSTATUS AS BudgetCheckStatus,
        source_data.BUDGETCHECKSTATUSMESSAGE AS BudgetCheckStatusMessage,
        source_data.BUDGETREFID AS BudgetRefId,
        source_data.CHANGEDBYCODE AS ChangedByCode,
        source_data.CHARGEAMOUNTAMOUNT AS ChargeAmountAmount,
        source_data.CHARGEAMOUNTAPPROXAMOUNTINBASECURRENCY AS ChargeAmountApproxAmountInBaseCurrency,
        source_data.CHARGEAMOUNTCONVERSIONDATE AS ChargeAmountConversionDate,
        source_data.CHARGEAMOUNTCURRENCYCODE AS ChargeAmountCurrencyCode,
        source_data.CHARGEAMOUNTAMOUNTINREPORTINGCURRENCY AS ChargeAmountAmountInReportingCurrency,
        source_data.COLLABORATIONSTATECANCELREASONCODE AS CollaborationStateCancelReasonCode,
        source_data.COLLABORATIONSTATEMODE AS CollaborationStateMode,
        source_data.COLLABORATIONSTATEORDERCODE AS CollaborationStateOrderCode,
        source_data.COLLABORATIONSTATEREASONCODE AS CollaborationStateReasonCode,
        source_data.COLLABORATIONSTATESTATE AS CollaborationStateState,
        source_data.COLLABORATIONSTATESUPPLIERCODE AS CollaborationStateSupplierCode,
        source_data.COMPANYCODECODE AS CompanyCodeCode,
        source_data.CREATEDATE AS CreateDate,
        source_data.CUSTOMCATALOGPURCHASEORGCODE AS CustomCatalogPurchaseOrgCode,
        source_data.DISCOUNTAMOUNTAMOUNT AS DiscountAmountAmount,
        source_data.DISCOUNTAMOUNTAPPROXAMOUNTINBASECURRENCY AS DiscountAmountApproxAmountInBaseCurrency,
        source_data.DISCOUNTAMOUNTCONVERSIONDATE AS DiscountAmountConversionDate,
        source_data.DISCOUNTAMOUNTCURRENCYCODE AS DiscountAmountCurrencyCode,
        source_data.DISCOUNTAMOUNTAMOUNTINREPORTINGCURRENCY AS DiscountAmountAmountInReportingCurrency,
        source_data.ERPREQUISITIONIDCODE AS ERPRequisitionIdCode,
        source_data.EXTERNALREQID AS ExternalReqId,
        source_data.EXTERNALREQURL AS ExternalReqUrl,
        source_data.EXTERNALSOURCINGID AS ExternalSourcingId,
        source_data.HOLDTILLDATE AS HoldTillDate,
        source_data.INITIALUNIQUENAME AS InitialUniqueName,
        source_data.INVOICEDDATE AS InvoicedDate,
        source_data.ISEXTERNALREQ AS IsExternalReq,
        source_data.ISFORCAST AS IsForcast,
        source_data.ISSERVICEORDER AS IsServiceOrder,
        source_data.ISSERVICEREQUISITION AS IsServiceRequisition,
        source_data.LASTCHECKDATE AS LastCheckDate,
        source_data.LASTMODIFIEDDATE AS LastModifiedDate,
        source_data.NAME AS Name,
        source_data.NEXTVERSION AS NextVersion,
        source_data.NUMBERBILLED AS NumberBilled,
        source_data.NUMBERCLEARED AS NumberCleared,
        source_data.NUMBERRECEIVABLEORDERS AS NumberReceivableOrders,
        source_data.OBJECTTYPE AS ObjectType,
        source_data.ORDEREDDATE AS OrderedDate,
        source_data.ORDEREDSTATE AS OrderedState,
        source_data.ORIGINATINGSYSTEM AS OriginatingSystem,
        source_data.ORIGINATINGSYSTEMREFERENCEID AS OriginatingSystemReferenceId,
        source_data.PAYMENTTERMSCODE AS PaymentTermsCode,
        source_data.PRECOLLABORATIONTOTALCOSTAMOUNT AS PreCollaborationTotalCostAmount,
        source_data.PRECOLLABORATIONTOTALCOSTAPPROXAMOUNTINBASECURRENCY AS PreCollaborationTotalCostApproxAmountInBaseCurrency,
        source_data.PRECOLLABORATIONTOTALCOSTCONVERSIONDATE AS PreCollaborationTotalCostConversionDate,
        source_data.PRECOLLABORATIONTOTALCOSTCURRENCYCODE AS PreCollaborationTotalCostCurrencyCode,
        source_data.PRECOLLABORATIONTOTALCOSTAMOUNTINREPORTINGCURRENCY AS PreCollaborationTotalCostAmountInReportingCurrency,
        source_data.PREPARERCODE AS PreparerCode,
        source_data.PREVIOUSAPPROVALREQUESTSVERSION AS PreviousApprovalRequestsVersion,
        source_data.PREVIOUSVERSION AS PreviousVersion,
        source_data.PROCUREMENTUNITCODE AS ProcurementUnitCode,
        source_data.PROJECTID AS ProjectId,
        source_data.PROJECTTITLE AS ProjectTitle,
        source_data.REALTIMEBUDGETRESPONSECODE AS RealTimeBudgetResponseCode,
        source_data.RECEIVEDDATE AS ReceivedDate,
        source_data.RECEIVEDSTATE AS ReceivedState,
        source_data.REQUESTERCODE AS RequesterCode,
        source_data.RESUBMITDATE AS ResubmitDate,
        source_data.SENTDATE AS SentDate,
        source_data.SOURCINGSTATUS AS SourcingStatus,
        source_data.SOURCINGSTATUSMESSAGE AS SourcingStatusMessage,
        source_data.SOURCINGSTATUSSTRING AS SourcingStatusString,
        source_data.STATUSSTRING AS StatusString,
        source_data.SUBMITDATE AS SubmitDate,
        source_data.SUPPLIERCODE AS SupplierCode,
        source_data.TAXAMOUNTAMOUNT AS TaxAmountAmount,
        source_data.TAXAMOUNTAPPROXAMOUNTINBASECURRENCY AS TaxAmountApproxAmountInBaseCurrency,
        source_data.TAXAMOUNTCONVERSIONDATE AS TaxAmountConversionDate,
        source_data.TAXAMOUNTCURRENCYCODE AS TaxAmountCurrencyCode,
        source_data.TAXAMOUNTAMOUNTINREPORTINGCURRENCY AS TaxAmountAmountInReportingCurrency,
        source_data.TIMECREATED AS TimeCreated,
        source_data.TIMEUPDATED AS TimeUpdated,
        source_data.TOTALCOSTAMOUNT AS TotalCostAmount,
        source_data.TOTALCOSTAPPROXAMOUNTINBASECURRENCY AS TotalCostApproxAmountInBaseCurrency,
        source_data.TOTALCOSTCONVERSIONDATE AS TotalCostConversionDate,
        source_data.TOTALCOSTCURRENCYCODE AS TotalCostCurrencyCode,
        source_data.TOTALCOSTAMOUNTINREPORTINGCURRENCY AS TotalCostAmountInReportingCurrency,
        source_data.UNIQUENAME AS UniqueName,
        source_data.VATAMOUNTAMOUNT AS VATAmountAmount,
        source_data.VATAMOUNTAPPROXAMOUNTINBASECURRENCY AS VATAmountApproxAmountInBaseCurrency,
        source_data.VATAMOUNTCONVERSIONDATE AS VATAmountConversionDate,
        source_data.VATAMOUNTCURRENCYCODE AS VATAmountCurrencyCode,
        source_data.VATAMOUNTAMOUNTINREPORTINGCURRENCY AS VATAmountAmountInReportingCurrency,
        source_data.VERSIONNUMBER AS VersionNumber,
        source_data.VERSION AS Version,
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
        cast(REALMNAME as VARCHAR(16777216)) as REALMNAME,
        cast(REQUISITIONIDKEY as VARCHAR(16777216)) as REQUISITIONIDKEY,
        cast(REQUISITIONVERSIONKEY as NUMBER(38,0)) as REQUISITIONVERSIONKEY,
        cast(ACTIVE as BOOLEAN) as ACTIVE,
        cast(AMOUNTACCEPTEDAMOUNT as NUMBER(38,10)) as AMOUNTACCEPTEDAMOUNT,
        cast(AMOUNTACCEPTEDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTACCEPTEDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTACCEPTEDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTACCEPTEDCONVERSIONDATE,
        cast(AMOUNTACCEPTEDCURRENCYCODE as VARCHAR(16777216)) as AMOUNTACCEPTEDCURRENCYCODE,
        cast(AMOUNTACCEPTEDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTACCEPTEDAMOUNTINREPORTINGCURRENCY,
        cast(AMOUNTBILLEDAMOUNT as NUMBER(38,10)) as AMOUNTBILLEDAMOUNT,
        cast(AMOUNTBILLEDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTBILLEDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTBILLEDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTBILLEDCONVERSIONDATE,
        cast(AMOUNTBILLEDCURRENCYCODE as VARCHAR(16777216)) as AMOUNTBILLEDCURRENCYCODE,
        cast(AMOUNTBILLEDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTBILLEDAMOUNTINREPORTINGCURRENCY,
        cast(AMOUNTCLEAREDAMOUNT as NUMBER(38,10)) as AMOUNTCLEAREDAMOUNT,
        cast(AMOUNTCLEAREDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTCLEAREDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTCLEAREDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTCLEAREDCONVERSIONDATE,
        cast(AMOUNTCLEAREDCURRENCYCODE as VARCHAR(16777216)) as AMOUNTCLEAREDCURRENCYCODE,
        cast(AMOUNTCLEAREDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTCLEAREDAMOUNTINREPORTINGCURRENCY,
        cast(AMOUNTINVOICEDAMOUNT as NUMBER(38,10)) as AMOUNTINVOICEDAMOUNT,
        cast(AMOUNTINVOICEDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTINVOICEDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTINVOICEDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTINVOICEDCONVERSIONDATE,
        cast(AMOUNTINVOICEDCURRENCYCODE as VARCHAR(16777216)) as AMOUNTINVOICEDCURRENCYCODE,
        cast(AMOUNTINVOICEDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTINVOICEDAMOUNTINREPORTINGCURRENCY,
        cast(AMOUNTRECONCILEDAMOUNT as NUMBER(38,10)) as AMOUNTRECONCILEDAMOUNT,
        cast(AMOUNTRECONCILEDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTRECONCILEDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTRECONCILEDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTRECONCILEDCONVERSIONDATE,
        cast(AMOUNTRECONCILEDCURRENCYCODE as VARCHAR(16777216)) as AMOUNTRECONCILEDCURRENCYCODE,
        cast(AMOUNTRECONCILEDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTRECONCILEDAMOUNTINREPORTINGCURRENCY,
        cast(AMOUNTREJECTEDAMOUNT as NUMBER(38,10)) as AMOUNTREJECTEDAMOUNT,
        cast(AMOUNTREJECTEDAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as AMOUNTREJECTEDAPPROXAMOUNTINBASECURRENCY,
        cast(AMOUNTREJECTEDCONVERSIONDATE as TIMESTAMP_NTZ) as AMOUNTREJECTEDCONVERSIONDATE,
        cast(AMOUNTREJECTEDCURRENCYCODE as VARCHAR(16777216)) as AMOUNTREJECTEDCURRENCYCODE,
        cast(AMOUNTREJECTEDAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as AMOUNTREJECTEDAMOUNTINREPORTINGCURRENCY,
        cast(APPROVALREQUESTSVERSION as NUMBER(38,0)) as APPROVALREQUESTSVERSION,
        cast(APPROVEDDATE as TIMESTAMP_NTZ) as APPROVEDDATE,
        cast(APPROVEDSTATE as NUMBER(38,0)) as APPROVEDSTATE,
        cast(AREORDERSSTUCK as BOOLEAN) as AREORDERSSTUCK,
        cast(BLANKETORDERID as VARCHAR(16777216)) as BLANKETORDERID,
        cast(BLANKETORDERCODE as VARCHAR(16777216)) as BLANKETORDERCODE,
        cast(BUDGETCHECKSTATUS as NUMBER(38,0)) as BUDGETCHECKSTATUS,
        cast(BUDGETCHECKSTATUSMESSAGE as VARCHAR(16777216)) as BUDGETCHECKSTATUSMESSAGE,
        cast(BUDGETREFID as VARCHAR(16777216)) as BUDGETREFID,
        cast(CHANGEDBYCODE as VARCHAR(16777216)) as CHANGEDBYCODE,
        cast(CHARGEAMOUNTAMOUNT as NUMBER(38,10)) as CHARGEAMOUNTAMOUNT,
        cast(CHARGEAMOUNTAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as CHARGEAMOUNTAPPROXAMOUNTINBASECURRENCY,
        cast(CHARGEAMOUNTCONVERSIONDATE as TIMESTAMP_NTZ) as CHARGEAMOUNTCONVERSIONDATE,
        cast(CHARGEAMOUNTCURRENCYCODE as VARCHAR(16777216)) as CHARGEAMOUNTCURRENCYCODE,
        cast(CHARGEAMOUNTAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as CHARGEAMOUNTAMOUNTINREPORTINGCURRENCY,
        cast(COLLABORATIONSTATECANCELREASONCODE as VARCHAR(16777216)) as COLLABORATIONSTATECANCELREASONCODE,
        cast(COLLABORATIONSTATEMODE as NUMBER(38,0)) as COLLABORATIONSTATEMODE,
        cast(COLLABORATIONSTATEORDERCODE as VARCHAR(16777216)) as COLLABORATIONSTATEORDERCODE,
        cast(COLLABORATIONSTATEREASONCODE as VARCHAR(16777216)) as COLLABORATIONSTATEREASONCODE,
        cast(COLLABORATIONSTATESTATE as NUMBER(38,0)) as COLLABORATIONSTATESTATE,
        cast(COLLABORATIONSTATESUPPLIERCODE as VARCHAR(16777216)) as COLLABORATIONSTATESUPPLIERCODE,
        cast(COMPANYCODECODE as VARCHAR(16777216)) as COMPANYCODECODE,
        cast(CREATEDATE as TIMESTAMP_NTZ) as CREATEDATE,
        cast(CUSTOMCATALOGPURCHASEORGCODE as VARCHAR(16777216)) as CUSTOMCATALOGPURCHASEORGCODE,
        cast(DISCOUNTAMOUNTAMOUNT as NUMBER(38,10)) as DISCOUNTAMOUNTAMOUNT,
        cast(DISCOUNTAMOUNTAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as DISCOUNTAMOUNTAPPROXAMOUNTINBASECURRENCY,
        cast(DISCOUNTAMOUNTCONVERSIONDATE as TIMESTAMP_NTZ) as DISCOUNTAMOUNTCONVERSIONDATE,
        cast(DISCOUNTAMOUNTCURRENCYCODE as VARCHAR(16777216)) as DISCOUNTAMOUNTCURRENCYCODE,
        cast(DISCOUNTAMOUNTAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as DISCOUNTAMOUNTAMOUNTINREPORTINGCURRENCY,
        cast(ERPREQUISITIONIDCODE as VARCHAR(16777216)) as ERPREQUISITIONIDCODE,
        cast(EXTERNALREQID as VARCHAR(16777216)) as EXTERNALREQID,
        cast(EXTERNALREQURL as VARCHAR(16777216)) as EXTERNALREQURL,
        cast(EXTERNALSOURCINGID as VARCHAR(16777216)) as EXTERNALSOURCINGID,
        cast(HOLDTILLDATE as TIMESTAMP_NTZ) as HOLDTILLDATE,
        cast(INITIALUNIQUENAME as VARCHAR(16777216)) as INITIALUNIQUENAME,
        cast(INVOICEDDATE as TIMESTAMP_NTZ) as INVOICEDDATE,
        cast(ISEXTERNALREQ as BOOLEAN) as ISEXTERNALREQ,
        cast(ISFORCAST as BOOLEAN) as ISFORCAST,
        cast(ISSERVICEORDER as BOOLEAN) as ISSERVICEORDER,
        cast(ISSERVICEREQUISITION as BOOLEAN) as ISSERVICEREQUISITION,
        cast(LASTCHECKDATE as TIMESTAMP_NTZ) as LASTCHECKDATE,
        cast(LASTMODIFIEDDATE as TIMESTAMP_NTZ) as LASTMODIFIEDDATE,
        cast(NAME as VARCHAR(16777216)) as NAME,
        cast(NEXTVERSION as VARCHAR(16777216)) as NEXTVERSION,
        cast(NUMBERBILLED as NUMBER(38,10)) as NUMBERBILLED,
        cast(NUMBERCLEARED as NUMBER(38,10)) as NUMBERCLEARED,
        cast(NUMBERRECEIVABLEORDERS as NUMBER(38,0)) as NUMBERRECEIVABLEORDERS,
        cast(OBJECTTYPE as VARCHAR(16777216)) as OBJECTTYPE,
        cast(ORDEREDDATE as TIMESTAMP_NTZ) as ORDEREDDATE,
        cast(ORDEREDSTATE as NUMBER(38,0)) as ORDEREDSTATE,
        cast(ORIGINATINGSYSTEM as VARCHAR(16777216)) as ORIGINATINGSYSTEM,
        cast(ORIGINATINGSYSTEMREFERENCEID as VARCHAR(16777216)) as ORIGINATINGSYSTEMREFERENCEID,
        cast(PAYMENTTERMSCODE as VARCHAR(16777216)) as PAYMENTTERMSCODE,
        cast(PRECOLLABORATIONTOTALCOSTAMOUNT as NUMBER(38,10)) as PRECOLLABORATIONTOTALCOSTAMOUNT,
        cast(PRECOLLABORATIONTOTALCOSTAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as PRECOLLABORATIONTOTALCOSTAPPROXAMOUNTINBASECURRENCY,
        cast(PRECOLLABORATIONTOTALCOSTCONVERSIONDATE as TIMESTAMP_NTZ) as PRECOLLABORATIONTOTALCOSTCONVERSIONDATE,
        cast(PRECOLLABORATIONTOTALCOSTCURRENCYCODE as VARCHAR(16777216)) as PRECOLLABORATIONTOTALCOSTCURRENCYCODE,
        cast(PRECOLLABORATIONTOTALCOSTAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as PRECOLLABORATIONTOTALCOSTAMOUNTINREPORTINGCURRENCY,
        cast(PREPARERCODE as VARCHAR(16777216)) as PREPARERCODE,
        cast(PREVIOUSAPPROVALREQUESTSVERSION as NUMBER(38,0)) as PREVIOUSAPPROVALREQUESTSVERSION,
        cast(PREVIOUSVERSION as VARCHAR(16777216)) as PREVIOUSVERSION,
        cast(PROCUREMENTUNITCODE as VARCHAR(16777216)) as PROCUREMENTUNITCODE,
        cast(PROJECTID as VARCHAR(16777216)) as PROJECTID,
        cast(PROJECTTITLE as VARCHAR(16777216)) as PROJECTTITLE,
        cast(REALTIMEBUDGETRESPONSECODE as VARCHAR(16777216)) as REALTIMEBUDGETRESPONSECODE,
        cast(RECEIVEDDATE as TIMESTAMP_NTZ) as RECEIVEDDATE,
        cast(RECEIVEDSTATE as NUMBER(38,0)) as RECEIVEDSTATE,
        cast(REQUESTERCODE as VARCHAR(16777216)) as REQUESTERCODE,
        cast(RESUBMITDATE as TIMESTAMP_NTZ) as RESUBMITDATE,
        cast(SENTDATE as TIMESTAMP_NTZ) as SENTDATE,
        cast(SOURCINGSTATUS as NUMBER(38,0)) as SOURCINGSTATUS,
        cast(SOURCINGSTATUSMESSAGE as VARCHAR(16777216)) as SOURCINGSTATUSMESSAGE,
        cast(SOURCINGSTATUSSTRING as VARCHAR(16777216)) as SOURCINGSTATUSSTRING,
        cast(STATUSSTRING as VARCHAR(16777216)) as STATUSSTRING,
        cast(SUBMITDATE as TIMESTAMP_NTZ) as SUBMITDATE,
        cast(SUPPLIERCODE as VARCHAR(16777216)) as SUPPLIERCODE,
        cast(TAXAMOUNTAMOUNT as NUMBER(38,10)) as TAXAMOUNTAMOUNT,
        cast(TAXAMOUNTAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as TAXAMOUNTAPPROXAMOUNTINBASECURRENCY,
        cast(TAXAMOUNTCONVERSIONDATE as TIMESTAMP_NTZ) as TAXAMOUNTCONVERSIONDATE,
        cast(TAXAMOUNTCURRENCYCODE as VARCHAR(16777216)) as TAXAMOUNTCURRENCYCODE,
        cast(TAXAMOUNTAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as TAXAMOUNTAMOUNTINREPORTINGCURRENCY,
        cast(TIMECREATED as TIMESTAMP_NTZ) as TIMECREATED,
        cast(TIMEUPDATED as TIMESTAMP_NTZ) as TIMEUPDATED,
        cast(TOTALCOSTAMOUNT as NUMBER(38,10)) as TOTALCOSTAMOUNT,
        cast(TOTALCOSTAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as TOTALCOSTAPPROXAMOUNTINBASECURRENCY,
        cast(TOTALCOSTCONVERSIONDATE as TIMESTAMP_NTZ) as TOTALCOSTCONVERSIONDATE,
        cast(TOTALCOSTCURRENCYCODE as VARCHAR(16777216)) as TOTALCOSTCURRENCYCODE,
        cast(TOTALCOSTAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as TOTALCOSTAMOUNTINREPORTINGCURRENCY,
        cast(VATAMOUNTAMOUNT as NUMBER(38,10)) as VATAMOUNTAMOUNT,
        cast(VATAMOUNTAPPROXAMOUNTINBASECURRENCY as NUMBER(38,10)) as VATAMOUNTAPPROXAMOUNTINBASECURRENCY,
        cast(VATAMOUNTCONVERSIONDATE as TIMESTAMP_NTZ) as VATAMOUNTCONVERSIONDATE,
        cast(VATAMOUNTCURRENCYCODE as VARCHAR(16777216)) as VATAMOUNTCURRENCYCODE,
        cast(VATAMOUNTAMOUNTINREPORTINGCURRENCY as NUMBER(38,10)) as VATAMOUNTAMOUNTINREPORTINGCURRENCY,
        cast(VERSIONNUMBER as NUMBER(38,0)) as VERSIONNUMBER,
        cast(UNIQUENAME as VARCHAR(16777216)) as UNIQUENAME,
        cast(CUSTOMFIELD_BPO as BOOLEAN) as CUSTOMFIELD_BPO,
        cast(CUSTOMFIELD_BUYERDETAILS as VARCHAR(16777126)) as CUSTOMFIELD_BUYERDETAILS,
        cast(CUSTOMFIELD_BUYERNAME as VARCHAR(16777126)) as CUSTOMFIELD_BUYERNAME,
        cast(CUSTOMFIELD_COMPANYNAME as VARCHAR(16777126)) as CUSTOMFIELD_COMPANYNAME,
        cast(CUSTOMFIELD_ENDDATE as TIMESTAMP_NTZ) as CUSTOMFIELD_ENDDATE,
        cast(CUSTOMFIELD_ISBPO as BOOLEAN) as CUSTOMFIELD_ISBPO,
        cast(CUSTOMFIELD_ISBAANSPECIFIC as BOOLEAN) as CUSTOMFIELD_ISBAANSPECIFIC,
        cast(CUSTOMFIELD_STARTDATE as TIMESTAMP_NTZ) as CUSTOMFIELD_STARTDATE,
        cast(CUSTOMFIELD_UPSNUMBER as VARCHAR(16777126)) as CUSTOMFIELD_UPSNUMBER,
        cast(VERSION as NUMBER(38,0)) as VERSION,
        cast(LASTUPDATED as TIMESTAMP_NTZ) as LASTUPDATED,
        cast(ISHISTORICAL as VARCHAR(16777216)) as ISHISTORICAL,
        cast(AUDIT_LOG_ID as varchar(128)) as AUDIT_LOG_ID,
        cast(_ROW_HASH as varchar(128)) as _ROW_HASH
    from transform_data
    )
select distinct * from type_data