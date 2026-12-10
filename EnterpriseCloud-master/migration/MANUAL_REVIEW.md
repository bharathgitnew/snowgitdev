# Manual review: files not mechanically convertible

`migration/tools/convert_dbt_sql.py` converted all 5,515 `.sql`/`.SQL` files across
all 37 domains (see `migration/tools/convert_dbt_sql.py` and the batch run it
was driven with). 107 of those files still contain Snowflake-only syntax the
script deliberately leaves untouched rather than guess at, because each case
needs a human to read the actual JSON/array shape and rewrite the logic, not
a regex substitution. Every file below still has its original (now-partially
converted) Snowflake SQL and will NOT compile against Databricks SQL until
hand-fixed.

## By category

- **LATERAL FLATTEN (88 files)** — Snowflake's `LATERAL FLATTEN(input => col)`
  has no single Databricks equivalent; depending on the actual shape it needs
  either `LATERAL VIEW explode(...)`/`posexplode(...)` or an `explode()` call
  in a subquery, and the right form depends on whether the flattened column is
  an array or an object, and whether the caller needs the index. Most of these
  are a recurring handful of templates (SHAREPOINT_ORACLE_DEPARTMENT/REGION/
  SEGMENT reference-data flattens repeated per domain, Monday.com/Azure DevOps/
  Ariba/PowerBI/Prefect/DTEX/KnowBe4/MobileIron JSON-array ingestion flattens),
  so once one instance per source is hand-converted the rest of that source's
  occurrences should follow the same pattern.
- **PARSE_JSON (26 files)** — `PARSE_JSON(x)` has no direct Databricks
  function; depending on use it becomes `from_json(x, schema)`,
  `try_variant_get`, or a cast through `STRING`, and needs the actual JSON
  shape to pick the right one (same files as several of the LATERAL FLATTEN
  ones above, since PARSE_JSON commonly feeds a FLATTEN in the same model —
  mostly the Ariba procurement bronze models).
- **TO_VARCHAR( (7 files)** — a `TO_VARCHAR(expr, 'fmt')` whose format string
  isn't in the script's `DATE_FORMAT_MAP` (Snowflake→Spark date-pattern
  mapping only covers the formats seen elsewhere in the project); needs a
  human to read the literal format and add the mapping or write the
  equivalent `date_format`/numeric-format call directly.
- **LISTAGG (6 files)** — `LISTAGG(... ORDER BY ...)` cases the script leaves
  alone on purpose: `ORDER BY ... DESC`, or `DISTINCT` combined with an
  `ORDER BY` on a *different* column than the aggregated one — in both cases
  collapsing to `collect_set`/`array_sort` would silently change the output
  order or drop the intended sort key, so these need a hand-written
  `transform(array_sort(collect_list(struct(...))), ...)` that matches the
  specific order/distinct combination.

## Full list

All paths are relative to `astro_datautility/dags/dbt/dbt_databricks/models/`.

- `tea_intel_sms/bronze/BRONZE__TEA_INTEL_SMS__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `tea_logistics/bronze/BRONZE__TEA_LOGISTICS__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `tea_logistics/bronze/BRONZE__TEA_LOGISTICS__SHAREPOINT_ORACLE_REGION.SQL` -- LATERAL FLATTEN
- `tea_logistics/bronze/BRONZE__TEA_LOGISTICS__SHAREPOINT_ORACLE_SEGMENT.SQL` -- LATERAL FLATTEN
- `tea_logistics/silver/SILVER__TEA_LOGISTICS__TEA_UPS_TRANSCATION_HISTORY.SQL` -- LISTAGG
- `tea_planning/bronze/BRONZE__TEA_PLANNING__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `tea_sales_revenue/bronze/BRONZE__TEA_SALES_REVENUE__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `tea_service/bronze/BRONZE__TEA_SERVICE__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `tea_service/bronze/BRONZE__TEA_SERVICE__SHAREPOINT_ORACLE_REGION.SQL` -- LATERAL FLATTEN
- `tea_service/bronze/BRONZE__TEA_SERVICE__SHAREPOINT_ORACLE_SEGMENT.SQL` -- LATERAL FLATTEN
- `tea_service/bronze/BRONZE__TEA_SERVICE__SHAREPOINT_PAIDSERVICEQUOTE.SQL` -- LATERAL FLATTEN
- `tea_service/bronze/BRONZE__TEA_SERVICE__SHAREPOINT_SERVICECONTRACTSFLEXTSRS.SQL` -- LATERAL FLATTEN
- `tea_strategic_business_operations/bronze/BRONZE__TEA_STRATEGIC_BUSINESS_OPERATIONS__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `tea_strategic_business_operations/bronze/BRONZE__TEA_STRATEGIC_BUSINESS_OPERATIONS__SHAREPOINT_ORACLE_REGION.SQL` -- LATERAL FLATTEN
- `tea_strategic_business_operations/bronze/BRONZE__TEA_STRATEGIC_BUSINESS_OPERATIONS__SHAREPOINT_ORACLE_SEGMENT.SQL` -- LATERAL FLATTEN
- `tea_technical_support/bronze/BRONZE__TEA_TECHNICAL_SUPPORT__MONDAY_ENGINEERING_CHANGE_CONTROL.SQL` -- LATERAL FLATTEN
- `tea_technical_support/bronze/BRONZE__TEA_TECHNICAL_SUPPORT__MONDAY_ENGINEERING_CHANGE_CONTROL_ACTIVITY_LOG.SQL` -- LISTAGG, LATERAL FLATTEN
- `tea_technical_support/bronze/BRONZE__TEA_TECHNICAL_SUPPORT__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `tea_technical_training/bronze/BRONZE__TEA_TECHNICAL_TRAINING__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `tee_sales_service_admin/bronze/BRONZE__TEE_SALES_SERVICE_ADMIN__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `teh_applications/bronze/BRONZE__TEH_APPLICATIONS__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `teh_data_ops/bronze/BRONZE__TEH_DATA_OPS__ATLAN_TABLES.SQL` -- PARSE_JSON
- `teh_data_ops/gold/GOLD__TEH_DATA_OPS__ATLAN_DQ_AUDIT.SQL` -- LATERAL FLATTEN
- `teh_data_ops/silver/SILVER__TEH_DATA_OPS__PULL_REQUESTS.SQL` -- LATERAL FLATTEN
- `teh_data_ops/silver/SILVER__TEH_DATA_OPS__USER_STORIES.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_equipment_sales/bronze/BRONZE__TEH_EQUIPMENT_SALES__POWERBI_DATASETS.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/bronze/BRONZE__TEH_EQUIPMENT_SALES__POWERBI_DATASOURCES.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/bronze/BRONZE__TEH_EQUIPMENT_SALES__POWERBI_GATEWAYS.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/bronze/BRONZE__TEH_EQUIPMENT_SALES__POWERBI_GROUPS.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/bronze/BRONZE__TEH_EQUIPMENT_SALES__PREFECT_FLOW.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/bronze/BRONZE__TEH_EQUIPMENT_SALES__PREFECT_FLOW_RUN.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/bronze/BRONZE__TEH_EQUIPMENT_SALES__PREFECT_LOGS.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/bronze/BRONZE__TEH_EQUIPMENT_SALES__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/bronze/BRONZE__TEH_EQUIPMENT_SALES__SHAREPOINT_ORACLE_REGION.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/bronze/BRONZE__TEH_EQUIPMENT_SALES__SHAREPOINT_ORACLE_SEGMENT.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/bronze/BRONZE__TEH_EQUIPMENT_SALES__SIRFIS_TOOL_INSTALLATION.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/gold/GOLD__TEH_EQUIPMENT_SALES__LATEST_QUOTE_PRICE.SQL` -- LATERAL FLATTEN
- `teh_equipment_sales/gold/GOLD__TEH_EQUIPMENT_SALES__US_EQUIPMENT_ACCEPTANCE_REVENUE_RECOGNITION_ROLLUP_ALL_WO_SERIAL_NO.SQL` -- LISTAGG
- `teh_equipment_sales/gold/GOLD__TEH_EQUIPMENT_SALES__US_EQUIPMENT_ACCEPTANCE_REVENUE_RECOGNITION_ROLLUP_TOOL_W_SERIAL_NO.SQL` -- LISTAGG
- `teh_equipment_sales/gold/GOLD__TEH_EQUIPMENT_SALES__US_EQUIPMENT_SHIP_REVENUE_RECOGNITION_ROLLUP_ALL_WO_SERIAL_NO.SQL` -- LISTAGG
- `teh_equipment_sales/gold/GOLD__TEH_EQUIPMENT_SALES__US_EQUIPMENT_SHIP_REVENUE_RECOGNITION_ROLLUP_TOOL_W_SERIAL_NO.SQL` -- LISTAGG
- `teh_equipment_sales/silver/SILVER__TEH_EQUIPMENT_SALES__ORDER_PROCESS_TRACKING_LEGACY_OPPORTUNITY.SQL` -- TO_VARCHAR(
- `teh_equipment_sales/silver/SILVER__TEH_EQUIPMENT_SALES__ORDER_PROCESS_TRACKING_OPPORTUNITY.SQL` -- TO_VARCHAR(
- `teh_finance/bronze/BRONZE__TEH_FINANCE__SHAREPOINT_ORACLE_CUSTOMER.SQL` -- LATERAL FLATTEN
- `teh_finance/bronze/BRONZE__TEH_FINANCE__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `teh_finance/bronze/BRONZE__TEH_FINANCE__SHAREPOINT_ORACLE_GL_ACCOUNT.SQL` -- LATERAL FLATTEN
- `teh_finance/bronze/BRONZE__TEH_FINANCE__SHAREPOINT_ORACLE_PC_MGMT_HIERARCHY.SQL` -- LATERAL FLATTEN
- `teh_finance/bronze/BRONZE__TEH_FINANCE__SHAREPOINT_ORACLE_REGION.SQL` -- LATERAL FLATTEN
- `teh_finance/bronze/BRONZE__TEH_FINANCE__SHAREPOINT_ORACLE_SALES_CATEGORY.SQL` -- LATERAL FLATTEN
- `teh_finance/bronze/BRONZE__TEH_FINANCE__SHAREPOINT_ORACLE_SEGMENT.SQL` -- LATERAL FLATTEN
- `teh_infosec/bronze/BRONZE__TEH_INFOSEC__DTEX_DATA.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_infosec/bronze/BRONZE__TEH_INFOSEC__KNOWBE4_REPORTING_ACCOUNT.SQL` -- LATERAL FLATTEN
- `teh_infosec/bronze/BRONZE__TEH_INFOSEC__KNOWBE4_REPORTING_PHISHING_CAMPAIGNS.SQL` -- LATERAL FLATTEN
- `teh_infosec/bronze/BRONZE__TEH_INFOSEC__KNOWBE4_REPORTING_PHISHING_SECURITY_TESTS.SQL` -- LATERAL FLATTEN
- `teh_infosec/bronze/BRONZE__TEH_INFOSEC__MOBILEIRON_DEVICES_SEARCHRESULTS.sql` -- LATERAL FLATTEN
- `teh_infosec/bronze/BRONZE__TEH_INFOSEC__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `teh_international_trade/bronze/BRONZE__TEH_INTERNATIONAL_TRADE__MONDAY_TCD_MASTER_PROD_WORKING.SQL` -- LATERAL FLATTEN
- `teh_international_trade/silver/SILVER__TEH_INTERNATIONAL_TRADE__FREIGHT_COST_TRACKING.SQL` -- TO_VARCHAR(
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICEAPPROVALRECORD.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICEAPPROVALREQUEST.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICEHEADER.SQL` -- PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICELINEITEM.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICERECONCILIATIONAPPROVALREQUEST.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICERECONCILIATIONATTACHMENT.SQL` -- LATERAL FLATTEN
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICERECONCILIATIONEXCEPTION.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICERECONCILIATIONHEADER.SQL` -- PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICERECONCILIATIONLINEITEM.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICERECONCILIATIONPAYMENT.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICERECONCILIATIONSPLITACCOUNTING.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_INVOICESPLITACCOUNTING.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_PURCHASEORDERHEADER.SQL` -- PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_PURCHASEORDERLINEITEM.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_PURCHASEORDERSPLITACCOUNTING.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_RECEIPTAPPROVALREQUEST.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_RECEIPTHEADER.SQL` -- PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_RECEIPTLINEITEM.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_REQUISITIONAPPROVALRECORD.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_REQUISITIONAPPROVALREQUEST.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_REQUISITIONHEADER.SQL` -- PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_REQUISITIONLINEITEM.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_procurement/bronze/BRONZE__TEH_PROCUREMENT__ARIBA_REQUISITIONSPLITACCOUNTING.SQL` -- LATERAL FLATTEN, PARSE_JSON
- `teh_product_support/bronze/BRONZE__TEH_PRODUCT_SUPPORT__SIRFIS_SIRFIS_TOOL_INSTALLATION.SQL` -- LATERAL FLATTEN
- `teh_product_support/bronze/BRONZE__TEH_PRODUCT_SUPPORT__SIRFIS_SIRFIS_TOOL_INSTALLATION_BASE_HIST.SQL` -- LATERAL FLATTEN
- `teh_revenue_cogs/bronze/BRONZE__TEH_REVENUE_COGS__SHAREPOINT_ORACLE_CUSTOMER.SQL` -- LATERAL FLATTEN
- `teh_revenue_cogs/bronze/BRONZE__TEH_REVENUE_COGS__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `teh_revenue_cogs/bronze/BRONZE__TEH_REVENUE_COGS__SHAREPOINT_ORACLE_GL_ACCOUNT.SQL` -- LATERAL FLATTEN
- `teh_revenue_cogs/bronze/BRONZE__TEH_REVENUE_COGS__SHAREPOINT_ORACLE_REGION.SQL` -- LATERAL FLATTEN
- `teh_revenue_cogs/bronze/BRONZE__TEH_REVENUE_COGS__SHAREPOINT_ORACLE_SALES_CATEGORY.SQL` -- LATERAL FLATTEN
- `teh_revenue_cogs/bronze/BRONZE__TEH_REVENUE_COGS__SHAREPOINT_ORACLE_SEGMENT.SQL` -- LATERAL FLATTEN
- `teh_sales_to_installation/silver/SILVER__TEH_SALES_TO_INSTALLATION__LATEST_QUOTE_PRICE.SQL` -- LATERAL FLATTEN
- `teh_support_services/bronze/BRONZE__TEH_SUPPORT_SERVICES__SHAREPOINT_ORACLE_DEPARTMENT.SQL` -- LATERAL FLATTEN
- `tmea_engineering/bronze/BRONZE__TMEA_ENGINEERING__MONDAY_ENGINEERING_ACTION_REQUESTS.SQL` -- LATERAL FLATTEN
- `tmea_engineering/bronze/BRONZE__TMEA_ENGINEERING__MONDAY_TMEA_PROJECTS_TOP_LEVEL.SQL` -- LATERAL FLATTEN
- `tmea_engineering/bronze/BRONZE__TMEA_ENGINEERING__MONDAY_WORK_ITEMS.SQL` -- LATERAL FLATTEN
- `tmea_engineering/bronze/BRONZE__TMEA_ENGINEERING__SHAREPOINT_ENGINEERING_ACTION_REQUEST_HIST.SQL` -- LATERAL FLATTEN
- `tmea_engineering/bronze/BRONZE__TMEA_ENGINEERING__TMEA_AZURE_DEVOPS_WORK_ITEM_DETAILS.SQL` -- PARSE_JSON
- `tmea_manufacturing/bronze/BRONZE__TMEA_MANUFACTURING__MONDAY_CUE_ORDER_TRACKING.SQL` -- LATERAL FLATTEN
- `tmea_manufacturing/bronze/BRONZE__TMEA_MANUFACTURING__MONDAY_ENGINEERING_ACTION_REQUESTS.SQL` -- LATERAL FLATTEN
- `tmea_manufacturing/bronze/BRONZE__TMEA_MANUFACTURING__MONDAY_TMEA_PROJECTS_TOP_LEVEL.SQL` -- LATERAL FLATTEN
- `tmea_manufacturing/bronze/BRONZE__TMEA_MANUFACTURING__MONDAY_WORK_ITEMS.SQL` -- LATERAL FLATTEN
- `tmea_manufacturing/gold/GOLD__TMEA_MANUFACTURING__MATERIAL_LIFECYCLE.SQL` -- TO_VARCHAR(
- `tmea_manufacturing/silver/SILVER__TMEA_MANUFACTURING__ITEMS_UNIT_COSTING_ITEMIZATION_PRODUCT_COSTING.sql` -- TO_VARCHAR(
- `tmea_manufacturing/silver/SILVER__TMEA_MANUFACTURING__PRODUCT_COSTING_COST_COMPONENTS_COGS_MFD.sql` -- TO_VARCHAR(
- `tmea_manufacturing/silver/SILVER__TMEA_MANUFACTURING__PRODUCT_COSTING_HEADER_DATA.sql` -- TO_VARCHAR(
- `tmea_product_support_group/bronze/BRONZE__TMEA_PRODUCT_SUPPORT_GROUP__SHAREPOINT_REQUEST_FOR_QUOTE.SQL` -- LATERAL FLATTEN
- `tmea_quality/bronze/BRONZE__TMEA_QUALITY__SHAREPOINT_ENGINEERING_ACTION_REQUEST_HIST.SQL` -- LATERAL FLATTEN
- `tmea_supply_chain/bronze/BRONZE__TMEA_SUPPLY_CHAIN__SHAREPOINT_ENGINEERING_ACTION_REQUEST_HIST.SQL` -- LATERAL FLATTEN

## Legacy dbt_project: 44 more flagged files

Same converter (`migration/tools/convert_dbt_sql.py`), same categories, run
against the legacy `dbt_project` port (3,872 models total; see
`migration/dbt_project/PLAN.md` and `migration/BLOCKERS.md`, "Update
(legacy dbt_project port)"): 34 LATERAL FLATTEN, 9 PARSE_JSON, 3 LISTAGG,
2 TO_VARCHAR(, 1 unmapped date format. All paths are relative to
`astro_datautility/dags/dbt/dbt_databricks/models/legacy_dbt_project/`.

- `common/prefect/COMMON__PREFECT__DETAILED_LOGS.sql` -- LISTAGG
- `common/reports/COMMON__REPORTS__CONSIGNMENT_REPLENISHMENT.sql` -- unmapped date format
- `common/reports/COMMON__REPORTS__NCDR_NON_CONSUMED_REPORT_SNAPSHOTS.sql` -- TO_VARCHAR(
- `common/reports/COMMON__REPORTS__TEA_UPS_TRANSACTION_HISTORY.sql` -- LISTAGG
- `common/saph/COMMON__SAPH__DETAILED_LOGS.sql` -- LISTAGG
- `common/wisdom/COMMON__WISDOM__FCN_ANNOUNCEMENT_EVIDENCE_US.sql` -- TO_VARCHAR(
- `ods/ariba/ODS__ARIBA__INVOICEHEADER.sql` -- PARSE_JSON
- `ods/ariba/ODS__ARIBA__INVOICELINEITEM.sql` -- LATERAL FLATTEN, PARSE_JSON
- `ods/ariba/ODS__ARIBA__PURCHASEORDERHEADER.sql` -- PARSE_JSON
- `ods/ariba/ODS__ARIBA__PURCHASEORDERLINEITEM.sql` -- LATERAL FLATTEN, PARSE_JSON
- `ods/ariba/ODS__ARIBA__PURCHASEORDERSPLITACCOUNTING.sql` -- LATERAL FLATTEN, PARSE_JSON
- `ods/ariba/ODS__ARIBA__RECEIPTLINEITEM.sql` -- LATERAL FLATTEN, PARSE_JSON
- `ods/ariba/ODS__ARIBA__REQUISITIONHEADER.sql` -- PARSE_JSON
- `ods/ariba/ODS__ARIBA__REQUISITIONLINEITEM.sql` -- LATERAL FLATTEN, PARSE_JSON
- `ods/azure_devops/ODS__AZURE_DEVOPS__PULL_REQUESTS.sql` -- LATERAL FLATTEN
- `ods/knowbe4/ODS__KNOWBE4__REPORTING_ACCOUNT.sql` -- LATERAL FLATTEN
- `ods/knowbe4/ODS__KNOWBE4__REPORTING_PHISHING_CAMPAIGNS.sql` -- LATERAL FLATTEN
- `ods/knowbe4/ODS__KNOWBE4__REPORTING_PHISHING_SECURITY_TESTS.sql` -- LATERAL FLATTEN
- `ods/powerbi/ODS__POWERBI__DATASETS.sql` -- LATERAL FLATTEN
- `ods/powerbi/ODS__POWERBI__DATASOURCES.sql` -- LATERAL FLATTEN
- `ods/powerbi/ODS__POWERBI__GATEWAYS.sql` -- LATERAL FLATTEN
- `ods/powerbi/ODS__POWERBI__GROUPS.sql` -- LATERAL FLATTEN
- `ods/prefect/ODS__PREFECT__FLOW.sql` -- LATERAL FLATTEN
- `ods/prefect/ODS__PREFECT__FLOW_RUN.sql` -- LATERAL FLATTEN
- `ods/prefect/ODS__PREFECT__LOGS.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__CUE_REPAIR_TICKET.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__CUSTOMER_DEMO.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__DESIGN_CONTROL.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__GROUPS.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__INCOMING_PART_INSPECTION.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__ORACLE_CUSTOMER.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__ORACLE_DEPARTMENT.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__ORACLE_GL_ACCOUNT.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__ORACLE_PC_MGMT_HIERARCHY.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__ORACLE_REGION.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__ORACLE_SALES_CATEGORY.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__ORACLE_SEGMENT.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__PAIDSERVICEQUOTE.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__PAIDSERVICESOREQUEST.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__PAID_SERVICE_CUSTOMER_PO.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__REQUEST_FOR_QUOTE.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__SERVICECONTRACTSFLEXTSRS.sql` -- LATERAL FLATTEN
- `ods/sharepoint/ODS__SHAREPOINT__USERREQUESTS.sql` -- LATERAL FLATTEN
- `ods/tmea_azure_devops/ODS__TMEA_AZURE_DEVOPS__WORK_ITEM_DETAILS.sql` -- PARSE_JSON

## DAG layer: driver DAGs with an unconverted extract import

**Resolved.** All 37 domain `DRIVER_*_DBX.py` DAGs in
`astro_datautility/dags/dbx/` previously had 11 files pointing at an
unconverted extract script (`getCopyFile`, `getKanbanize`, `getCRMFile`,
`getSapData`, `getSFTPFile`, `getMobileIronData`, `getKnowBe4Data`,
`getSharePointFile`), and 5 files pointing at a then-unconverted
`SYSTEM_*` trigger target (`SYSTEM_GET_ATLAN_DATA`, `SYSTEM_GET_BOX_FILES`,
`SYSTEM_GET_SFTP_FILES`, `SYSTEM_GET_SERVICENOW_DATA`). Both gaps closed
once the extract scripts and `SYSTEM_*` DAGs were converted (see
`migration/BLOCKERS.md`, "DAG layer + Python extract layer, second pass")
-- all 37 domain driver DAGs now repoint cleanly, with the two remaining,
genuinely-unconvertible exceptions below.

**Resolved.** `DRIVER_TEA_LOGISTICS_DBX.py` and
`DRIVER_TEH_EQUIPMENT_SALES_DBX.py`'s `dbt_run_operator.create_dbt_task`
calls (legacy `dbt_project` target) now use the dbx-aliased
`create_dbt_task_dbx`, since `dbt_project` has a Databricks port now (see
`migration/BLOCKERS.md`, "Update (legacy dbt_project port)"). Both files
still leave their live `SYSTEM_UPDATE_ATLAN` trigger unconverted -- a
separate, still-open gap (item 10), unrelated to the dbt step.

## DAG layer: the 41 source-system driver DAGs (non-domain)

Converted (`dags/dbx/DRIVER_<name>_DBX.py`), following the same recipe:
extract-script import(s) repointed to `include/Python/dbx/`, dbt step
repointed only where it already targeted the NEW_PLATFORM project,
`SYSTEM_*` trigger targets repointed to `_DBX` for the 21 now-converted
DAGs, `on_failure_callback` added, function/call-site renamed `_DBX`.

**Resolved.** The following 29 originally had a dbt step pointing at the
legacy `dbt_project` (via the `dbt_run_operator.create_dbt_task` helper,
or a literal `trigger_dag_id='DBT_EXECUTION'`/`'DBT_DEPS'`); all 29 are
now repointed at the ported project (`create_dbt_task_dbx` /
`DBT_EXECUTION_NEW_PLATFORM_DBX`), model selector strings unchanged --
see `migration/BLOCKERS.md`, "Update (legacy dbt_project port)":

`DRIVER_AZUREAD`, `DRIVER_AZURE_DEVOPS`, `DRIVER_CARMA`, `DRIVER_CSDPRO`,
`DRIVER_FILE`, `DRIVER_FINANCE_RUNS`, `DRIVER_GEM`, `DRIVER_GMX`,
`DRIVER_GMX_ON_DEMAND`, `DRIVER_IPR`, `DRIVER_ITHD`, `DRIVER_KRONOS`,
`DRIVER_LANSWEEPER`, `DRIVER_NOW`, `DRIVER_OPT`, `DRIVER_OUTSYSTEMS`,
`DRIVER_POWERBI`, `DRIVER_PROPHET`, `DRIVER_QVICS`, `DRIVER_ROSETTA`,
`DRIVER_RTISS`, `DRIVER_SPO`, `DRIVER_SUPPLIER`, `DRIVER_TEACOMMON`,
`DRIVER_TELQS`, `DRIVER_TGIS`, `DRIVER_TIRS`, `DRIVER_WISDOM`,
`DRIVER_WORKDAY` (29 files). Of these, `DRIVER_IPR`'s `create_dbt_task`
import was actually unused (dead code, same in the Snowflake original) --
removed the unused import rather than repointing something never called.

12 of the 41 converted cleanly end-to-end from the start: `DRIVER_DEVOPS_SF_MONDAY`,
`DRIVER_MONDAY`, `DRIVER_OUTLOOK_ATTACHMENT`, `DRIVER_PARTS_SIRFIS`,
`DRIVER_SIRFIS`, `DRIVER_TELCUSTOMER` (its only dbt reference was already
commented out in the Snowflake original -- nothing live to flag),
`DRIVER_TEH_PURCHASE_ORDER_CHANGE_ORDER`, `DRIVER_TMEA_AZURE_DEVOPS`,
`DRIVER_TMEA_ECC6`, `DRIVER_TMEA_ECC6_11PM`, `DRIVER_TMEA_FINANCE_ADHOC`,
`DRIVER_TMEA_MANUFACTURING_ADHOC` (the last 4 are either NEW_PLATFORM-dbt
or have no dbt step at all -- pure Oracle extraction).

3 of the 41 (`DRIVER_TEH_PURCHASE_ORDER_CHANGE_ORDER`,
`DRIVER_TMEA_FINANCE_ADHOC`, `DRIVER_TMEA_MANUFACTURING_ADHOC`) also have a
live `SYSTEM_UPDATE_ATLAN` trigger reference, left unconverted (see
`migration/BLOCKERS.md` item 10).

A full post-repoint sweep across all 102 `dags/dbx/*.py` files for any
remaining live (uncommented) legacy `dbt_run_operator` import or literal
`DBT_EXECUTION`/`DBT_DEPS` trigger found one more file outside both lists
above: `DRIVER_TEA_THREEPL_OPERATIONS_DBX.py`, a 38th domain driver DAG
with a live `trigger_dag_id='DBT_EXECUTION'` an earlier pass missed --
fixed the same way (`'DBT_EXECUTION_NEW_PLATFORM_DBX'`).
