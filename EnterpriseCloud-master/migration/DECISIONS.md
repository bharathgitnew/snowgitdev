# Migration decisions

Record of every fill-in from the original task spec, as resolved with the user, plus
decisions I made unilaterally while implementing (flagged as such so they can be
revisited).

## Resolved with the user

1. **Astro deployment names.** Git branches `sit` / `qa` / `master` map to Astro
   deployments whose `ASTRO_DEPLOYMENT_NAME` is `DEV` / `QA` / `PROD` respectively.
   Real Astro deployment IDs were not provided — see BLOCKERS.md.

2. **Unity Catalog layout.** One UC catalog per environment (`dev` / `qa` / `prod`
   for models; `lz_dev` / `lz_qa` / `lz_prod` for landing, per spec). Within a
   catalog, schema = `<layer>_<domain>`, e.g. `bronze_tea_direct_purchasing`,
   `silver_tea_direct_purchasing`, `gold_tea_direct_purchasing`.
   This was a two-step decision: the first round picked "schema = layer" alone,
   but discovering that bronze/silver/gold table aliases are physically
   duplicated across ~37 domains in Snowflake (3,472 bronze model files total)
   meant that design would collide. The user confirmed the corrected
   `<layer>_<domain>` naming. Table aliases themselves are unchanged.

3. **Timestamp / timezone display.** Store UTC, display `America/Chicago`.
   Applies to new DAG schedules and any new report-layer display logic.
   The existing `dbt_date:time_zone` var, which drives incremental/business-day
   boundary logic, was deliberately left as `'America/Chicago'` (unchanged from
   Snowflake) to preserve Snowflake-parity on "today"/"yesterday" cutoffs — this
   is my own judgment call, not something separately re-confirmed with the user.

4. **Domain order.** "As it is in the repo" — read as the alphabetical directory
   listing of `dbt_tel/models/`. Full 37-domain order, first domain
   `tea_direct_purchasing`:
   tea_direct_purchasing, tea_diverse_systems_and_solutions, tea_gce_afs,
   tea_intel_sms, tea_logistics, tea_planning, tea_sales_revenue, tea_service,
   tea_spares_revenue, tea_strategic_business_operations, tea_technical_support,
   tea_technical_training, tea_threepl_operations, tee_sales_service_admin,
   tee_spares_support, teh_applications, teh_data_ops, teh_ehs,
   teh_equipment_sales, teh_finance, teh_human_resources, teh_infosec,
   teh_international_trade, teh_procurement, teh_product_support,
   teh_revenue_cogs, teh_sales_to_installation, teh_support_services,
   tmea_engineering, tmea_equipment_sales, tmea_finance, tmea_manufacturing,
   tmea_product_support_group, tmea_quality, tmea_safety, tmea_supply_chain,
   ttca_quality.
   This reading has not been read back to the user as a literal list; flag if
   it needs correcting.

5. **JSON landing column type.** Native Databricks `VARIANT` (not `STRING`),
   extracted via `try_variant_get`/`variant_get` with bracket-quoted JSON paths
   (`$["Path"]`) to handle field names with special characters safely. Requires
   DBR 15.3+ or current-gen serverless SQL warehouses.

## My own judgment calls (not separately confirmed)

- `models/_src/baan_sources.yml`: the Snowflake source has a second database,
  `SNOWFLAKE_LZ_HVR`, for the HVR-replicated `BAAN_ORACLE_LIVE` source — there is
  no equivalent in the spec's env var list. Pointed it at the same
  `DATABRICKS_LZ_CATALOG` as a placeholder. See BLOCKERS.md — whether HVR
  replication has (or needs) its own Databricks landing target is unresolved.
- `is_tel_incremental()` macro: fixed a pre-existing dead-code bug in the
  Snowflake original (a boolean clause placed textually after the `return()`
  call, making it unreachable) when porting to Databricks. The Snowflake file
  itself was not touched.
- `tel_incremental` materialization: delegates entirely to dbt-databricks'
  built-in `incremental` materialization via the `materialization_<name>_<adapter>`
  naming convention, rather than reimplementing merge/insert_overwrite logic.
- `dbt_expectations.expect_row_values_to_have_recent_data` test arguments used
  `datepart: hours` (plural) throughout `bronze/_models.yml`, copied verbatim
  from Snowflake. Databricks' `dateadd` macro only accepts singular date parts
  (`hour`, not `hours`), so all occurrences were changed to `datepart: hour`.
  This is a mechanical adapter-compatibility fix, not a business-logic change.
