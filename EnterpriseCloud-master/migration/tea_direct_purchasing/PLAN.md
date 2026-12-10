# Plan: tea_direct_purchasing

> **Note on ordering**: per the working rules, this plan should have been written
> *before* any conversion work started. It wasn't — the `dbt_databricks` project
> skeleton and this domain's models were built first, and this file is being
> written retroactively to document what was done and what remains. Flagging
> this gap rather than silently backfilling it. No further domain will start
> conversion before its PLAN.md exists.

## Scope

Domain 1 of 37, per `migration/DECISIONS.md` #4. Snowflake DAG
`DRIVER_TEA_DIRECT_PURCHASING`, dbt folder `tea_direct_purchasing` in the
`dbt_tel` project (bronze/silver/gold).

## Inventory and disposition

### DAG
- `dags/DRIVER_TEA_DIRECT_PURCHASING.py` (Snowflake, schedule `02 7 * * *`,
  PROD only, triggers `SYSTEM_UPDATE_ATLAN`) →
  **to create**: `dags/dbx/DRIVER_TEA_DIRECT_PURCHASING_DBX.py`. Same schedule,
  tags, task order, params (`dbt_folder="tea_direct_purchasing"`,
  `domainGuid="6173f392-0645-4d98-ac90-780ba9a3a710"`). dbt tasks point at
  `DBT_EXECUTION_NEW_PLATFORM_DBX` instead of `DBT_EXECUTION_NEW_PLATFORM`. Add
  `on_failure_callback: on_failure_alert` to `default_args`. **Not started.**

### dbt execution helper
- `include/Python/dbt_run_operator_new_platform.py` +
  `dags/DBT_EXECUTION_NEW_PLATFORM.py` (Snowflake) →
  **to create**: a Databricks-equivalent helper + `DBT_EXECUTION_NEW_PLATFORM_DBX`
  DAG, pointed at `dbt_databricks`/`tel_databricks` profiles instead of
  `dbt_tel`. **Not started.**

### dbt project (Databricks target)
- `dags/dbt/dbt_databricks/` created from scratch this session: `dbt_project.yml`,
  `macros/tel_incremental.sql`, `macros/is_tel_incremental.sql`,
  `macros/generate_schema_name.sql`, `tests/generic/platform_tests.sql`,
  `packages.yml` + `packages.lock.yml`, `DEV_PROFILES`/`QA_PROFILES`/`PROD_PROFILES`
  profiles. **Done** — these are project-wide, not domain-specific, so later
  domains reuse them as-is.

### Sources (`models/_src/*.yml`)
Ported (verbatim copy + `SNOWFLAKE_LZ` → `DATABRICKS_LZ_CATALOG` substitution),
based on an actual grep of every `source()` call used inside this domain's
models: `sapapi_sources.yml`, `saph_sources.yml`, `baan_sources.yml` (incl.
`BAAN_ORACLE_LIVE`, see BLOCKERS.md #3), `mdm_sources.yml`, `file_sources.yml`,
`sharepoint_sources.yml`, `prophet_sources.yml`, `threepl_sources.yml`,
`_static_sources.yml` (the last one was missed in the first pass, found via a
`dbt parse` failure and added). **Done.**

### Models (135 files: 104 bronze, 22 silver, 12 gold + 3 `_models.yml`)
Converted with `migration/tools/convert_dbt_sql.py` (mechanical regex-based
conversion, see the script's own docstring and `migration/REPORT.md`-equivalent
notes). 8 files needed hand conversion beyond the script (`TO_VARCHAR`, `IFF`,
`LISTAGG`, one non-standard `datediff` unit) — see Current Work history / the
script's flagged-issues output. `_models.yml` docs copied verbatim (pure YAML,
no conversion needed) except `datepart: hours` → `datepart: hour` for
`dbt_expectations` test args (Databricks' `dateadd` macro requires singular
date parts). **Done** for SQL conversion; **not yet validated** by a live
`dbt build` (see BLOCKERS.md #2).

### Python extract scripts
Not yet inventoried for this domain specifically — none of
`include/Python/dbx/` has been started. **Not started.**

### Configs (`include/Configuration/*.json`)
Not yet reviewed for this domain. **Not started.**

## Next steps, in order
1. Resolve BLOCKERS.md #2 (real target workspace/catalogs) enough to run a
   live `dbt build`.
2. Run the full check list in `migration/CHECKS.md` and record real output in
   `migration/tea_direct_purchasing/REPORT.md`.
3. Inventory and convert this domain's Python extract scripts.
4. Create the `_DBX` DAG and dbt-execution helper.
5. Wire alerting, write the runbook section of REPORT.md.
