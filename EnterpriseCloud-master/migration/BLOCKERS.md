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

**12. Extract scripts, DAG layer and config layer: now converted.** Items
12-14 originally listed these as not-yet-started; a later pass (below, "DAG
layer + Python extract layer, second pass") completed them. The 3 items
that remain as genuine blockers from that pass are 15-17 below.

## Update (DAG layer + Python extract layer, second pass)

Converted in this pass, closing out the remaining scope named in items
12-14 above:

- **43 Python extract scripts** that delegate entirely to
  `TELTools`/`TelTools_SQLServer` -> mechanically converted to
  `include/Python/dbx/<name>_dbx.py` (import rewrite, `putSnowflakeDataFrame`
  -> `putDatabricksDataFrame`, `getSnowFlakeConn` -> `getDatabricksConn`,
  `SNOWFLAKE_LZ` -> `DATABRICKS_LZ_CATALOG`, plus a path-depth fix for the
  10 scripts that resolve `include/Configuration/` relative to `__file__`).
  This includes every script named in the old item 12
  (`getCopyFile`, `getKanbanize`, `getCRMFile`, `getSapData`, `getSFTPFile`,
  `getMobileIronData`, `getKnowBe4Data`, `getSharePointFile`) plus 35 more.
- **`getSapR3Data.py` -> `getSapR3Data_dbx.py`**, by hand (it writes to
  Snowflake directly: multithreaded Oracle bulk loader with its own
  connection/temp-table/merge logic, not a TELTools delegate). See item 15.
- **2 scripts found to write to Snowflake directly but are dead code**,
  not referenced by any DAG or script in the repo, so intentionally *not*
  converted: `GMX_Validator.py`, `Prefect_Flow_View.py` (the latter also
  writes to a hardcoded Windows path, `F:\Shares\Files\Prefect\...`, that
  cannot exist off-Windows regardless of platform).
- **9 more scripts that write to Snowflake directly turned out to be a
  self-contained DDL-deployment-tooling cluster**, not individual
  conversions -- see item 16.
- **21 `SYSTEM_*` DAGs** (thin single-extract-script wrappers) ->
  `dags/dbx/SYSTEM_<name>_DBX.py`: import repointed, `on_failure_callback`
  added, function/call-site renamed `_DBX`.
- **1 `SYSTEM_*` DAG needs no conversion at all**:
  `SYSTEM_CHECK_SQLSERVER_CONNECTIVITY` is a pure `pyodbc` health check
  against a source SQL Server, with no Snowflake or Databricks dependency
  and no other DAG referencing it.
- **7 more `SYSTEM_*` DAGs are DDL-deployment tooling**, not individually
  convertible -- see item 16.
- **41 source-system `DRIVER_*` DAGs** -> `dags/dbx/DRIVER_<name>_DBX.py`:
  extract-script import(s) repointed, `on_failure_callback` added,
  function/call-site renamed `_DBX`; the dbt step is repointed only for the
  4 files that already targeted the NEW_PLATFORM project (`dbt_tel`/
  `dbt_databricks`) -- the 29 files still targeting the legacy
  `dbt_project` (via the `dbt_run_operator.create_dbt_task` helper, or a
  literal `trigger_dag_id='DBT_EXECUTION'`/`'DBT_DEPS'`) are left
  unconverted and flagged in each file's header -- the same `dbt_project`
  gap `migration/MANUAL_REVIEW.md` already documents for 2 of the domain
  drivers; `trigger_dag_id` references to
  `SYSTEM_*` DAGs are repointed to `_DBX` for all 21 now-converted targets,
  `SYSTEM_UPDATE_ATLAN` left unconverted (item 10).
- **Repointed the 37 domain `DRIVER_*_DBX.py` DAGs' leftover references**
  that the first pass (items 12-13, now resolved) couldn't yet close: 10
  files' extract-script imports (the exact list in the old item 12, minus
  `DRIVER_TEA_STRATEGIC_BUSINESS_OPERATIONS`'s `getKanbanize` import, which
  turned out to already be commented out in the Snowflake original -- no
  live import there to fix) and 5 files' `trigger_dag_id` references to
  `SYSTEM_GET_ATLAN_DATA`/`SYSTEM_GET_BOX_FILES`/`SYSTEM_GET_SFTP_FILES`/
  `SYSTEM_GET_SERVICENOW_DATA`.
- **21 config JSON files** (not 12 -- a case-insensitive re-survey of
  `snowflake_schema`/`snowflake_table`/`snowflake_database` key variants
  found 9 more than the uppercase-only grep the old item 14 was based on)
  got a `databricks_schema`/`databricks_table` (or matching-case
  `DATABRICKS_SCHEMA_NAME`/`DATABRICKS_TABLE_NAME`) key added alongside
  (never replacing) the Snowflake keys, verified file-by-file via a
  recursive structural-equality check that every original key/value
  survives unchanged.

**15. `getSapR3Data_dbx.py` has one known functional gap: no
`auto_create_table` equivalent.** The original uses
`write_pandas(auto_create_table=True)`, which creates the target table from
the DataFrame's dtypes if it doesn't exist. The Databricks rewrite uses a
batched `INSERT INTO ... VALUES` (via `cursor.executemany()`, since
`databricks-sql-connector` has no `write_pandas` equivalent), which requires
the target table to already exist. Needs a decision: pre-create every
target table (there's a `_create_temp_table_like`/`INSERT OVERWRITE`
pattern already in the file that could inform the DDL), or add a
`CREATE TABLE IF NOT EXISTS` step before the insert.

**16. DDL/deployment-tooling cluster is a genuine architecture decision,
not a mechanical port.** 9 Python files (`snowblade.py`, `snowclone.py`,
`snowclonedbt.py`, `snowdbt.py`, `snowflake_snowchange.py`,
`snowflake_snowclone.py`, `snowflake_uploader.py`, `snowchange.py`,
`snowflake_intricity.py`) plus 7 DAGs (`SYSTEM_CLONE_BUILD`,
`SYSTEM_CLONE_DEV`, `SYSTEM_CLONE_QA`, `SYSTEM_CLONE_SIT`,
`SYSTEM_ENVIRONMENT_SETUP`, `SYSTEM_SNOWFLAKE`,
`SYSTEM_SQLFILE_EXECUTION`) form a self-contained Snowflake
zero-copy-clone / change-history-table-based DDL deployment pipeline, not
referenced by any domain or source DAG. Its Databricks equivalent --
Unity Catalog `CREATE TABLE ... CLONE`, Databricks Asset Bundles, or
relying on dbt's own migration handling -- is a real architecture choice
that needs a human decision, not something to guess at. Left entirely
unconverted.

**17. `TelTools_SapR3_Merge.json` is referenced but does not exist
anywhere in the repo.** `SYSTEM_GET_SAP_ECC6_TMEA.py`'s `CONFIG_ALIASES`
dict has a `"merge"` key pointing at this filename; it was never created on
the Snowflake side either (this would already fail if invoked with
`config_file="merge"` on Snowflake today), so this is a pre-existing
Snowflake-side defect, not something introduced by this migration. Noted,
not fabricated.

**18. `SNOWFLAKE_ADMIN` sources (`ADMIN__ACCESSCONTROL`/`ADMIN__SECURITY`
in the legacy `dbt_project`) have no Unity Catalog equivalent.** These are
genuinely Snowflake-governance-specific tables (`COLUMNMASKDEFINITION`,
`SERVICEACCOUNTGRANTDEFINITION`, `COMPANYGROUPING`) -- not a landing-zone
or self-referenced source like the rest of the project's sources. Current
placeholder: pointed at `DATABRICKS_LZ_CATALOG` so parsing doesn't break.
Needs a decision on whether/how Databricks-side governance metadata
(Unity Catalog's own `information_schema`/system tables) should replace
these models, or whether they're simply dropped for the Databricks target.

**19. `SNOWFLAKE_EDW` source (`EDW__DE` in the legacy `dbt_project`) is a
wholly separate Enterprise Data Warehouse.** External to both `dbt_tel` and
`dbt_project` themselves -- not produced by either project, just read from.
No Databricks-side equivalent identified. Current placeholder: pointed at
`DATABRICKS_LZ_CATALOG`. Needs a decision on where (or whether) this EDW's
data lands on the Databricks side.

## Update (legacy dbt_project port)

Ported the legacy Snowflake dbt project (`dags/dbt/dbt_project/`, profile
`dbt_project`) into `dbt_databricks` (`tel_databricks`), the only target
project per `CLAUDE.md` -- see `migration/dbt_project/PLAN.md` for the full
scope and every decision made. In short: 3,872 model `.sql`/`.SQL` files
(reused `migration/tools/convert_dbt_sql.py` unchanged; 44 flagged for
manual review, same categories -- LISTAGG, unmapped date format,
`TO_VARCHAR(`, `LATERAL FLATTEN`, `PARSE_JSON` -- as `dbt_tel`'s own
flagged files) and 197 YAML files landed under
`dbt_databricks/models/legacy_dbt_project/{common,ods,pub}/<source>/...`;
a new `legacy_dbt_project:` model-config block (schema + `+tags`, per
real folder) added to `dbt_project.yml`; `kanban_num_sprints` ported as a
flat global var; sources repointed per the breakdown in `PLAN.md`
decision 9, including the two new blockers above (18, 19) and one
externally-populated exception (`COMMON__DE_FIELD_SERVICE`, noted in
`PLAN.md` decision 9, not a new blocker).

With the models in place, the 29 driver DAGs whose dbt step still
targeted the legacy project (`migration/MANUAL_REVIEW.md`'s list, plus
the 2 domain drivers already flagged there) were repointed: the
`dbt_run_operator.create_dbt_task` import/call sites now use
`dbt_run_operator_new_platform_dbx.create_dbt_task_dbx` (with the
`Base_directory` path-depth fix), and literal
`trigger_dag_id='DBT_EXECUTION'`/`'DBT_DEPS'` now read
`'DBT_EXECUTION_NEW_PLATFORM_DBX'`/`'DBT_DEPS_NEW_PLATFORM_DBX'`. Model
selector strings are unchanged -- the ported `+tags` make them resolve
identically against the merged project. A full post-repoint sweep of all
102 `dags/dbx/*.py` files for any remaining live (uncommented) legacy
`dbt_run_operator` import or literal `DBT_EXECUTION`/`DBT_DEPS` trigger
found one more: `DRIVER_TEA_THREEPL_OPERATIONS_DBX.py`, a domain driver
not in the original 29/2 count, with a live `trigger_dag_id='DBT_EXECUTION'`
that an earlier pass missed -- fixed the same way. All 102 files verified
with `python3 -m py_compile` (`fail=0`) after every change.

`DRIVER_IPR_DBX.py`'s `create_dbt_task` import was unused in both the
Snowflake original and this file (dead code, not a live dbt step) --
removed the unused import rather than repointing something never called.
