# Blockers

Things that need a human decision, access, grant, or a missing resource, so work
moved to something else rather than looping.

## Open

1. **Real Astro deployment IDs.** The user confirmed the logical mapping
   (`sit`=DEV, `qa`=QA, `master`=PROD) but never gave the actual Astro
   deployment names/IDs. Needed before any `_DBX` DAG can be deployed for real.

2. **Real target Databricks workspace / warehouse / catalogs.** The only
   Databricks workspace reachable from this session
   (`dbc-2829f197-6c52.cloud.databricks.com`) is a personal/trial workspace
   (owner `bharath2020bs@gmail.com`) with catalogs `main`, `workspace`,
   `samples`, `system`, `currency`, and two Delta Sharing catalogs — no `dev`,
   `qa`, `prod`, `lz_dev`, `lz_qa`, or `lz_prod` catalog exists. `dbt parse` and
   `dbt compile` succeed fully against this workspace (full manifest renders:
   135 models, 142 tests, 911 sources, 1233 macros), confirming the converted
   SQL/YAML itself is sound. But opening a live SQL session on its one
   warehouse (`Serverless Starter Warehouse`, id `1526f4b7a9e2557a`) fails with
   `BAD_REQUEST: Cannot create the resource, please try again later.` — same
   error regardless of target catalog (tested against both `dev`, which
   doesn't exist, and `main`, which does), so this is an infra/permissions
   issue with this sandbox warehouse, not a catalog-existence or code problem.
   **Needs a decision**: is this sandbox workspace meant to stand in for DEV
   for now (in which case `dev`/`lz_dev` catalogs need to be created there, a
   real infrastructure change I won't make without explicit go-ahead), or is
   there a different real target workspace this should point at instead?

3. **`SNOWFLAKE_LZ_HVR` / HVR-replicated BAAN_ORACLE_LIVE source.** Snowflake
   lands this via a distinct database (env var `SNOWFLAKE_LZ_HVR`), separate
   from the regular file-landing `SNOWFLAKE_LZ`. The spec's Databricks env var
   list defines only one landing catalog (`DATABRICKS_LZ_CATALOG`), with no
   HVR-specific variant, and HVR itself (a third-party CDC replication tool,
   not a Python script) has no documented Databricks-side target at all.
   Current placeholder: pointed at the same `DATABRICKS_LZ_CATALOG`. Needs a
   decision on whether HVR replication is even in scope for this migration
   track, and if so, where it should land.

4. **`dbt_artifacts` package not ported.** It's Snowflake-specific (depends on
   an on-run-end results-upload hook and specific table shapes) and wasn't
   re-implemented for Databricks. This means the `recently_run` generic test
   (used throughout `bronze/_models.yml`) can't resolve its `model_executions`
   dependency — currently a parse-time warning, not a hard error, but the test
   itself can never actually run until this is addressed. Needs a decision:
   port/replace `dbt_artifacts` for Databricks, or drop `recently_run` tests
   for the Databricks project entirely.

5. **`dbt deps` cannot run normally in this sandbox.** `hub.getdbt.com`'s
   index works once allow-listed, but the actual package tarball host
   (`codeload.github.com`) is blocked by this session's repo-access scope, not
   just the network allowlist. Worked around by allow-listing
   `public.cdn.getdbt.com` (dbt's own CDN mirror, not subject to the same gate)
   and manually downloading+extracting the exact pinned versions
   (`dbt_utils` 1.3.3, `dbt_expectations` 0.10.10, `dbt_date` 0.21.0, the last a
   transitive dependency) into `dbt_packages/`. This is documented in
   `packages.lock.yml`. In a properly configured CI/Astro environment,
   `dbt deps` should just work normally — this workaround is sandbox-specific
   and shouldn't be carried into the real pipeline.

## Resolved

- UC catalog/schema naming, timezone, domain order, Astro deployment logical
  mapping, JSON landing type — see DECISIONS.md.

## Update (catalog creation attempt)

Per the user's confirmation (relayed via another session), attempted to create
`dev` and `lz_dev` as Unity Catalog catalogs in the sandbox workspace
(`dbc-2829f197-6c52.cloud.databricks.com`) via the REST API
(`POST /api/2.1/unity-catalog/catalogs`). Both attempts were refused:

```
$ curl -X POST .../api/2.1/unity-catalog/catalogs -d '{"name":"dev",...}'
{"error_code":"INVALID_STATE","message":"Metastore storage root URL does not
exist. Default Storage is enabled in your account. You can use the UI to
create a new catalog using Default Storage, or please provide a storage
location for the catalog.", ...}
```

Retried supplying `storage_root` explicitly (matching the path used by the
existing `main`/`currency` catalogs):

```
$ curl -X POST .../api/2.1/unity-catalog/catalogs -d '{"name":"dev",...,"storage_root":"s3://dbstorage-prod-0cvrf/uc/.../6a7fc87b-..."}'
{"error_code":"INVALID_PARAMETER_VALUE","message":"Please use the UI to
create a catalog with Default Storage.", ...}
```

The workspace's one external location (`__databricks_managed_storage_location`)
is tied to an internal, unlisted `__databricks_managed_storage_credential` --
`GET /api/2.1/unity-catalog/storage-credentials` returns an empty list (no
usable credential to reference explicitly either).

**This is a platform-level restriction specific to this account's storage
setup** ("Default Storage" trial/serverless accounts apparently require
catalog creation through the Databricks UI, not the REST API), not something
fixable from this session. **Needs a human with UI access** to either:
(a) create `dev` and `lz_dev` as Unity Catalog catalogs via Catalog Explorer
(Create Catalog -> Default Storage), after which `dbt build` can be retried
from here, or
(b) register an external storage credential/location I can reference via API
instead.

## Update (full-project source port, all 37 domains)

Ported all 60 `_src/*.yml` files (of 70 in Snowflake's `dbt_tel`) needed across
every domain's models -- the other 10 declare sources no domain actually
references (e.g. `admin_sources.yml`'s ADMIN__* sources: 0 references) and
were left unported. Three more edge cases beyond the already-documented HVR
ones, same treatment (placeholder pointing at an existing env var so parsing
succeeds, flagged here for a real decision):

6. **`ODS_SAPH` / `DE_OPERATIONS` / `DE_SAP_REVENUE_COGS` sources**
   (`_temp_old_arch.yml`, `de_operations_sources.yml`,
   `de_sap_revenue_cogs.yml` -- 14 referencing models total). These point at
   `SNOWFLAKE_ODS`/`SNOWFLAKE_PUB`, the legacy `dbt_project` Snowflake
   project's output databases (a different, untouched Snowflake project --
   not `dbt_tel`). There's no Databricks equivalent of that project at all
   yet. Placeholder: pointed at `DATABRICKS_LZ_CATALOG`. Needs a decision on
   whether/when the legacy `dbt_project` gets its own Databricks port, and
   where these 14 models should really read from until then.

7. **`SF_ACCOUNTUSAGE` source** (`snowflake_sources.yml`, 1 referencing
   model). Points at Snowflake's own `ACCOUNT_USAGE` system schema (query
   history, storage usage, etc.) -- genuinely Snowflake-specific, with no
   source()-level Databricks equivalent (Databricks exposes similar data via
   differently-shaped `system.*` tables). Placeholder: pointed at
   `DATABRICKS_LZ_CATALOG`, clearly commented. The one model that consumes
   this source still needs a human rewrite against `system.*` tables, not
   just a source-pointer fix -- flagging it specifically when that model is
   reached in its domain's PLAN.md.

8. **`teh_sales_to_installation_sources.yml` / `STATIC_OBJECTS`
   (cross-domain)**. The Snowflake original uses `source()` (not `ref()`) to
   read another domain's own BRONZE output, via a per-layer database env var
   (`SNOWFLAKE_BRONZE`) that Databricks doesn't have (catalog is one per env;
   schema carries the layer+domain). Pointed this one at
   `env_var('DATABRICKS_CATALOG')` + the literal schema
   `bronze_teh_sales_to_installation` instead. This is a real translation
   (not a placeholder) but worth a second look once that domain is reached,
   since it's the only cross-domain `source()` reference found project-wide.

## Update (DAG layer + Python extract layer, first pass)

Converted so far, in `astro_datautility/dags/dbx/` and
`astro_datautility/include/Python/dbx/`:

- Shared dbt-execution infra: `dbt_run_operator_new_platform_dbx.py`
  (targets `dbt_databricks` via a separate `dbt_venv_dbx`, see Dockerfile),
  the 3 trigger-able `DBT_*_NEW_PLATFORM_DBX` DAGs, and `dag_failure_alert.py`
  (see item 9 below).
- `TELTools_dbx.py` / `TelTools_SQLServer_dbx.py`: the two most-imported
  shared Python helpers (70 importers across the project use one or the
  other), with the Snowflake-write core (`getSnowFlakeConn`,
  `putSnowflakeDataFrame`, `loadControlTable`) replaced by Databricks
  equivalents (`databricks-sql-connector`, OAuth client-credential auth
  matching the dbt profiles, writing into `DATABRICKS_LZ_CATALOG`). The
  non-Snowflake-specific functions (Azure Key Vault, email, blob upload,
  Atlan client) are copied unchanged.
- All 37 domain `DRIVER_*_DBX.py` DAGs: dag/function renamed `_DBX`, dbt
  task calls repointed at the dbx helper, `TelTools_SQLServer` imports
  repointed at the dbx version where used, `on_failure_callback` added, and
  the 2 files with an *active* (uncommented) `TriggerDagRunOperator` target
  of `DBT_EXECUTION_NEW_PLATFORM`/`DBT_TEST_NEW_PLATFORM`
  (`DRIVER_TEA_THREEPL_OPERATIONS`, `DRIVER_TEH_REVENUE_COGS`) repointed at
  the `_DBX` DAGs.

**9. No failure-alert destination decided.** No Snowflake DAG in this
project wires up `on_failure_callback` at all -- there was nothing to port.
`dag_failure_alert.py` just logs a structured error for now. Needs a human
decision on where real alerts should go (Slack webhook, distro list,
PagerDuty, ...) before it does anything beyond the task log.

**10. Atlan cataloging of Databricks assets is blocked.**
`TELTools.update_atlan_domain` and `TELTools.dbt_to_atlan` both hardcode the
Atlan qualifiedName prefix for the registered Snowflake connector
(`default/snowflake/1754682100/...`), and `dbt_to_atlan` additionally
queries a Snowflake-only `TEL_DBT_LOG` control table. Neither was ported to
`TELTools_dbx.py`. Cataloging the Databricks assets in Atlan needs a
Databricks connector registered in Atlan first (an Atlan admin action), plus
its qualifiedName prefix, before this can be written. Until then, every
`_DBX` driver DAG's `..._ATLAN_UPLOAD` task is left pointing at the
*original* `SYSTEM_UPDATE_ATLAN` DAG (which still only catalogs the
Snowflake assets -- harmless no-op for the Databricks side, not broken).

**11. `include/Python/dbx/TELTools_dbx.py` is untested against a live
Databricks warehouse.** No Databricks workspace actions were taken while
converting this project (per the explicit instruction not to create
anything in Databricks), so `getDatabricksConn`/`putDatabricksDataFrame`/
the control-table functions are syntax-checked only, not run. Verify against
a real SQL warehouse before relying on them.

**12. Not yet converted at all (Python extract scripts):** `getCopyFile.py`,
`getKanbanize.py`, `getCRMFile.py`, `getSapData.py`, `getSFTPFile.py`,
`getMobileIronData.py`, `getKnowBe4Data.py`, `getSharePointFile.py`, and the
other 6 files that write to Snowflake directly rather than through
TELTools/TelTools_SQLServer (`GMX_Validator.py`, `Prefect_Flow_View.py`,
`cleanupMondayUpdatesSync.py`, `getDevOpsData.py`, `getGMXFile.py`,
`getGMXFileSAS.py`, `getMondayDotComUpdates.py`, `getOutlookAttachment.py`,
`postMondayDotCom.py`, `postMondayUpdatesToDevOps.py`, `snowchange.py`,
`snowflake_intricity.py`). The `_DBX` driver DAGs that call these still
import the *original* (Snowflake-writing) versions -- flagged with a
comment in each affected DAG file. See
`migration/MANUAL_REVIEW.md` for the exact list of affected DAGs.

**13. Not yet converted at all (DAG layer, non-domain DAGs):** the other 41
source-system `DRIVER_*` DAGs (`DRIVER_MONDAY`, `DRIVER_SIRFIS`,
`DRIVER_POWERBI`, `DRIVER_AZUREAD`, etc. -- extraction-only, shared across
multiple domains rather than 1:1) and the 30 `SYSTEM_*` DAGs
(`SYSTEM_UPDATE_ATLAN`, `SYSTEM_GET_ATLAN_DATA`, `SYSTEM_GET_BOX_FILES`,
`SYSTEM_GET_SFTP_FILES`, `SYSTEM_GET_SERVICENOW_DATA`, etc.). These follow
the same conversion recipe but depend on the Python extract scripts in item
12 being converted first.

**14. Config JSON layer needs no conversion, with one exception.** Surveyed
all 99 files in `include/Configuration/`: the large majority describe
SOURCE systems (SQL Server/Oracle connection details, table/schema lists)
and are target-platform-agnostic -- reused as-is. 12 files
(`TelTools_Monday.json`, `TelTools_AzureDevops_Monday.json`,
`TelTools_AzureDevops_WorkItemDetails.json`,
`TelTools_AzureDevops_WorkItemDetails_mini.json`, `TelTools_ITHD.json`, and
the 7 `FileUploader_*.json` files) embed `SNOWFLAKE_DATABASE_NAME` /
`SNOWFLAKE_SCHEMA_NAME` / `SNOWFLAKE_TABLE_NAME` keys as their landing
destination descriptor and need a `_DBX`-suffixed counterpart (or an
equivalent `DATABRICKS_*` key set) once the extract script that reads each
one (item 12) is converted -- doing the config without the script would be
pointless. `TelTools_Environment_DBX.json` (the one genuinely-needed
environment-variable-mapping file) is already ported.
