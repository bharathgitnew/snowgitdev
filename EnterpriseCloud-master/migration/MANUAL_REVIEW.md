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

## DAG layer: driver DAGs with an unconverted extract import

All 37 domain `DRIVER_*_DBX.py` DAGs in `astro_datautility/dags/dbx/` have
their dbt-execution path (and `TelTools_SQLServer`, where used) pointed at
the dbx helpers. The files below also call an extract script that has not
been converted yet (see `migration/BLOCKERS.md` items 11-13) -- their
extract `PythonOperator`/`@task` calls still import the *original*
Snowflake-writing module, flagged with a comment in the file itself:

- `DRIVER_TEA_GCE_AFS_DBX.py` -- `getCopyFile`
- `DRIVER_TEA_INTEL_SMS_DBX.py` -- `getCopyFile`
- `DRIVER_TEA_LOGISTICS_DBX.py` -- `getCopyFile`, and a legacy (`dbt_project`-targeting) `dbt_run_operator` import, left untouched
- `DRIVER_TEA_STRATEGIC_BUSINESS_OPERATIONS_DBX.py` -- `getKanbanize`
- `DRIVER_TEA_THREEPL_OPERATIONS_DBX.py` -- `getCopyFile`
- `DRIVER_TEH_DATA_OPS_DBX.py` -- `getKanbanize`
- `DRIVER_TEH_EQUIPMENT_SALES_DBX.py` -- `getCRMFile`, and a legacy `dbt_run_operator` import, left untouched
- `DRIVER_TEH_FINANCE_DBX.py` -- `getSapData`
- `DRIVER_TEH_HUMAN_RESOURCES_DBX.py` -- `getCopyFile`, `getSFTPFile`
- `DRIVER_TEH_INFOSEC_DBX.py` -- `getCopyFile`, `getMobileIronData`, `getKnowBe4Data`
- `DRIVER_TEH_INTERNATIONAL_TRADE_DBX.py` -- `getSharePointFile`

Every other domain DAG (26 of 37) converts cleanly with no unconverted
extract import.
