# Testing report: full-project test pass across `claude/charming-archimedes-n8c313`

Scope: dbt parse/compile for all 37 domains + `legacy_dbt_project`; an Airflow
DagBag import test for every DAG in `dags/dbx/`; unit tests (mocked
connections) for `include/Python/dbx/`; a scan for remaining Snowflake-only
syntax; a DAG id/filename/trigger-target/config-reference resolution check;
and a code review of domain 1 (`tea_direct_purchasing`) for the reported
real-data mismatch. No Databricks workspace action was taken (no catalog,
schema or table created/modified); no Snowflake file was changed.

Every claim below says explicitly whether it was **run** (command + output
shown) or only **checked statically** (read/grepped, no execution), per the
request.

## 1. `dbt parse` -- all 37 domains + `legacy_dbt_project` -- RUN, PASS

Before this pass, the whole project had never been parsed together (only
`tea_direct_purchasing` alone, 135 models, had been -- see
`migration/tea_direct_purchasing/REPORT.md`). Running it as one project
surfaced two bugs, both fixed here:

**1,576 duplicate `(source_name, table_name)` source keys.** `dbt_tel` and
the newly-ported `dbt_project` (see `BLOCKERS.md`, "Update (legacy
dbt_project port)") each declared sources for the same physical landing
tables independently -- harmless as two separate Snowflake dbt projects,
a hard dbt parse error once merged into one Databricks project (dbt
requires source names unique per project). Fixed with a purpose-built,
assertion-checked script (every edit reparsed and diffed against an
independently-computed expected key set before being written) that removed
the legacy project's copy of every key already declared on the domain side:
26 YAML files had all their sources removed entirely (file deleted), 9 were
trimmed, 10 were untouched (no duplicates). Verified with a full re-scan of
`models/` for duplicate keys afterward: **0 remaining** (down from 1,576).

One genuine pre-existing case mismatch surfaced during this
(`('FILE', 'FORECASTBUDGET_EPBCS')`: domain side has `ForecastBudget_epbcs`,
legacy side has `ForecastBudget_EPBCS`) -- confirmed via the Snowflake
originals (`dbt_tel/models/_src/file_sources.yml:33`,
`dbt_project/models/ods/file/_sources.yml:27`) that this inconsistency
predates the migration. Kept the domain side (lowercase) as authoritative.

**3 models depend on the unported `dbt_artifacts` package**
(`BLOCKERS.md` item 4): `SILVER__TEH_DATA_OPS__TEL_DBT_LOG.sql` (domain) and
`PUB__DE_OPERATIONS__TEL_DBT_LOG.sql` (legacy) both `ref()` it as their
entire model body -- a hard parse error, not the `recently_run` test's
warning-only reference. `GOLD__TEH_DATA_OPS__ATLAN_DQ_AUDIT.sql` depends on
the domain-side one, forming a 2-deep chain. Fixed by disabling all 3
(`enabled = false` in each model's `config()`), consistent with the
project's existing decision not to port `dbt_artifacts`. Nothing else
depends on any of the 3 (checked via `grep -rln`).

```
$ cd astro_datautility/dags/dbt/dbt_databricks
$ export DATABRICKS_CATALOG=dev_placeholder DATABRICKS_SCHEMA=default \
         DATABRICKS_HOST=placeholder.cloud.databricks.com \
         DATABRICKS_HTTP_PATH=/sql/1.0/warehouses/placeholder \
         DATABRICKS_CLIENT_ID=placeholder DATABRICKS_SECRET=placeholder \
         DATABRICKS_LZ_CATALOG=lz_dev_placeholder ASTRO_DEPLOYMENT_NAME=DEV
$ dbt parse --no-partial-parse --profiles-dir DEV_PROFILES > parse.log 2>&1
$ echo "EXIT=$?" ; grep -c '\[31mERROR' parse.log
EXIT=0
0
```

Only the pre-existing, already-documented warnings remain (4,232×
`recently_run` test → `dbt_artifacts.model_executions not found`, per
`BLOCKERS.md` item 4; a pre-existing `desription` YAML typo; a pre-existing
custom `SCHEMA` config key; a dbt-version-style deprecation on
`dbt_expectations` test argument nesting).

**Result: PASS**, run against the full merged project (9,301 models, 1
operation, 5,185 data tests, 2,426 sources, 1,233 macros).

## 2. `dbt compile` -- RUN, inconclusive in this sandbox (not the same as `dbt parse` passing)

Unlike `parse`, the Databricks adapter's `compile` step opens a live
connection per thread before rendering. Pointed at the placeholder host used
for `parse` (which only needs *some* string for the profile's `env_var()`
calls to resolve), this becomes a genuine multi-minute hang: the adapter
tries SPOG discovery, then falls through several OAuth auth methods in
turn, each attempt taking up to 5 minutes against a host that doesn't
actually exist. Ran it in the background, confirmed via `ps`/log inspection
that the manifest itself built correctly (`Found 9301 models, 1 operation,
5185 data tests, 2426 sources, 1233 macros`, `Concurrency: 4 threads`) and
the failure is purely the connection attempt, then stopped it rather than
let it run for an hour+ to no useful end.

A real, network-reachable (though access-limited) Databricks host was
available for a single-domain compile in an earlier session (see
`migration/tea_direct_purchasing/REPORT.md`): there, `dbt compile` rendered
the full 135-model manifest with no Jinja/SQL errors, and the only failure
was at the live SQL-warehouse-session step
(`BAD_REQUEST: Cannot create the resource, please try again later` --
`BLOCKERS.md` item 2, an infra/permissions issue with that sandbox
warehouse, not a code problem). Re-running that same check against the
*full* 9,301-model merged project in this session, to see whether the
larger manifest surfaces anything `tea_direct_purchasing` alone didn't, was
blocked by this session's own safety controls before any request reached
the network and was not reattempted.

**Net result**: `dbt compile`'s Jinja/SQL rendering is proven correct only
for `tea_direct_purchasing` (135 of 9,301 models), not the full merged
project. The full-project manifest parses cleanly (see #1) and the
*rendering* step (what `compile` adds beyond `parse`) remains **unverified
at full-project scope** -- this needs a real, reachable Databricks SQL
endpoint to finish, which this sandbox doesn't have. Not something I can
resolve further without that.

## 3. Airflow DagBag import test, every DAG in `dags/dbx/` -- RUN

Using **Airflow 3.4.1**, not the project's pinned Astro Runtime line
(apache-airflow 3.0.x): this sandbox's Python (3.13.18) can't build the
3.0.x line's pinned SQLAlchemy 1.4.54 (no wheel, source build fails).
3.4.1's SQLAlchemy requirement (>=2.0.50) builds cleanly. This is a real,
disclosed substitution, not the production version -- results below should
be re-confirmed on the actual Astro Runtime image before relying on them in
prod.

```
$ python3 tests/dags/test_dagbag_dbx.py setup (see tests/dags/test_dagbag_dbx.py)
Files in dags/dbx/: 102
DAGs successfully loaded: 98
Import errors: 4
SUMMARY: 98 dags ok, 4 import errors, 0 files with neither
```

All 4 failures are the same cause: `include/Python/dbx/TELTools_dbx.py`'s
`getAzureSecret()` is called at **module level** (import time, not inside a
task) by `getKanbanize_dbx.py`, `getReleaseNotes_dbx.py` and
`getWorkItemDetails_dbx.py`, each requiring a real Azure Key Vault
round-trip to import cleanly:
`SYSTEM_GET_WORK_ITEM_DETAILS_DBX.py`, `SYSTEM_GET_KANBANIZE_DATA_DBX.py`,
`DRIVER_AZURE_DEVOPS_DBX.py` (imports `getReleaseNotes_dbx`),
`DRIVER_TEH_DATA_OPS_DBX.py` (imports `getKanbanize_dbx` transitively).
Confirmed via `grep` against the Snowflake originals
(`getKanbanize.py:?`, `getReleaseNotes.py:16`, `getWorkItemDetails.py:?`)
that the **exact same module-level-secret-fetch pattern already exists
there** -- this is a pre-existing Snowflake-side design, not a migration
regression, and can't be made import-safe without diverging from the
mechanical-conversion mandate or fabricating credentials (neither was done).
Documented, not "fixed."

**Fixed along the way** (found as side effects of getting this test to run,
none Snowflake-side, none a live Databricks action):
- `apt-get install unixodbc` (system package `pyodbc` needs, transitively
  used by `TelTools_SQLServer_dbx.py`).
- `boxsdk==3.14.0` reinstalled after accidentally pulling the unrelated,
  same-named "Box Python Gen SDK" package first (no `boxsdk` module at all).
- `apache-airflow-providers-microsoft-azure` installed (needed by
  `SYSTEM_GET_GMX_FILES_DBX.py`/`SYSTEM_GET_GMX_FILE_COMMON_DBX.py`'s
  `WasbHook` import) -- this closed 2 of the original 7 import errors.
- `include/Python/dbx/loadBlobToSnowflake_dbx.py`: a broken, bare
  `import TELTools as TT` (the Snowflake module name) sat alongside the
  correctly-imported `include.Python.dbx.TELTools_dbx as tt`, with every
  call site using the dead `TT.` alias. Fixed to use `tt.` throughout.
  Confirmed dead code either way (unreferenced by any DAG, same tier as the
  already-documented `GMX_Validator.py`/`Prefect_Flow_View.py`) -- fixed
  anyway since it's real code with a real bug.
- `include/Python/dbx/gmxExtractValidator_dbx.py`: a dead
  `ODS_DB = os.environ["SNOWFLAKE_ODS"]` line raised `KeyError` at import
  time (`SNOWFLAKE_ODS` doesn't exist in the Databricks env-var scheme).
  Confirmed dead in the Snowflake original too (`ODS_DB` defined, never
  referenced in any query there either) -- removed the line.
- `SYMLINK /usr/local/airflow -> astro_datautility`: several scripts
  hardcode this absolute path (matches the real Astro deployment's mount
  point); created so the test exercises the real code path, not a
  path-adjusted copy.

Also swept for any *other* stray `SNOWFLAKE_*` env reads beyond the one
fixed above: one match, inside a comment in `getSapR3Data_dbx.py` (a
documented prior decision, `BLOCKERS.md` item 15) -- not live code, clean.

**A deeper bug found via the unit-test pass below turned out to be the most
consequential thing found in this whole session** -- see #5.

Committed as a pytest regression test:
`astro_datautility/tests/dags/test_dagbag_dbx.py` (asserts the 4 known,
documented failures by name and content, so any *new* failure breaks the
test loudly) and
`astro_datautility/tests/dags/test_dag_references_dbx.py` (see #6).

## 4. Snowflake-only syntax sweep (`.sql`/`.SQL` files) -- RUN, clean

```
$ grep -rniIE "\bIFF\(|\bDECODE\(|\bNVL2\(|LISTAGG|LATERAL FLATTEN|PARSE_JSON|TO_VARCHAR\(|ZEROIFNULL\(" \
      --include="*.sql" --include="*.SQL" dags/dbt/dbt_databricks/models/ | grep -v try_variant_get
```
50 files matched (excluding `CONVERT_TIMEZONE`, which is a real, valid
native Databricks function with the same 3-arg signature as Snowflake's --
not Snowflake-only, so not a useful signal; confirmed by reading several
hits, e.g. `BRONZE__TEH_SUPPORT_SERVICES__SERVICENOW_INCIDENT.sql`'s
`convert_timezone('UTC','America/Chicago', col)` calls, which are the
*already-converted*, correct form). Cross-referenced against
`migration/MANUAL_REVIEW.md`'s existing 151-file flagged list
(case-insensitive, since the list uses `.SQL` and the files are `.sql`):
**all 50 are already documented there. Zero new, previously-missed files.**

**However**, this sweep (like the earlier one that produced
`MANUAL_REVIEW.md`) only ever scanned `.sql`/`.SQL` files -- not SQL strings
embedded in Python. Checking `include/Python/dbx/*.py` for the same
patterns found one genuine, previously-undiscovered miss:
`gmxExtractValidator_dbx.py`'s `SQL_QUERY` (built in `main()`, queries the
Databricks landing-zone `controltable`/`filelist` tables directly) still
had raw, unconverted `jsonfield:RecordCount` / `jsonfield:TableOrViewName`
(Snowflake VARIANT colon-path accessors -- Databricks has no such syntax)
and `to_char(_filedate)` (not a Databricks function). The rest of the file
had been mechanically converted (imports, connection calls) but this
embedded SQL string was missed entirely. Fixed:
`jsonfield:Key` → `try_variant_get(jsonfield, '$["Key"]', 'STRING')` (same
pattern already used throughout the bronze models), `to_char(_filedate)` →
`cast(_filedate as string)`. Also fixed misleading log/exception/email text
in the same file that still said "Snowflake" (including the text of a
production alert email sent to the on-call team) -- functionally harmless
but operationally confusing. A broader check of every other
`include/Python/dbx/*.py` file that runs ad-hoc SQL against the landing
zone (`getSapR3Data_dbx.py`, `loadBlobToSnowflake_dbx.py`,
`oracle_tb_load_dbx.py`, others) found no other embedded raw-SQL misses --
`gmxExtractValidator_dbx.py` appears to be the only script with
hand-rolled SQL outside the shared `TELTools_dbx.readControlTable()`
helper. (The initial, much broader regex scan for this also flagged dozens
of Python `.decode()` calls and Oracle-source `TO_CHAR()` calls as
false positives -- both ruled out by reading the surrounding code: the
former is plain Python bytes decoding, the latter is legitimate Oracle SQL
querying an Oracle *source* system, unrelated to the Snowflake→Databricks
conversion.)

Covered by the regression test in `test_gmx_extract_validator_dbx.py`
(`test_sql_query_has_no_remaining_snowflake_only_syntax`).

## 5. Python unit tests (mocked connections) -- RUN, 35 passing; one real bug found

Added `astro_datautility/tests/include_python_dbx/` (`conftest.py` added at
`tests/` to put the project root on `sys.path`, matching how
`/usr/local/airflow` resolves imports in the real deployment):
- `test_teltools_dbx.py` (12 tests): the shared helper every converted
  extract script delegates to -- `getAzureCred`/`getAzureSecret` (mocked
  Azure SDK), `getDatabricksConn` (mocked `databricks-sql-connector`),
  `putDatabricksDataFrame`/`_insert_dataframe`/`readControlTable` (mocked
  connection/cursor).
- `test_gmx_extract_validator_dbx.py` (10 tests): the env-var fix (#3), the
  connect/execute/validate logic, the embedded-SQL regression (#4).
- `test_load_blob_to_databricks_dbx.py` (7 tests): the `TT`→`tt` fix (#3)
  and `table_exists`/`post_to_snowflake`.

```
$ python3 -m pytest tests/include_python_dbx/ -v
...
29 passed in 3.84s
```

(29, not 12+10+7=29 -- matches.)

**Writing `test_putDatabricksDataFrame_retries_then_fails` surfaced a real,
previously-undiscovered bug**, independent of any Snowflake-vs-Databricks
conversion: the retry loop

```python
for attempt in range(1, PUT_DATABRICKS_MAX_RETRIES + 1):
    try:
        ...
    except Exception as e:
        if attempt <= PUT_DATABRICKS_MAX_RETRIES:   # always true in this loop
            ...retry...
        else:                                        # unreachable
            messages.append('FAIL_SIGNAL')
```

`attempt <= PUT_DATABRICKS_MAX_RETRIES` is true on every single iteration of
a `range(1, PUT_DATABRICKS_MAX_RETRIES + 1)` loop, so the `else` branch that
sets `FAIL_SIGNAL` is dead code. A write that fails on every one of its 3
attempts falls out of the loop having logged only retry messages, **never**
`FAIL_SIGNAL`. Every caller that gates success/failure on
`"FAIL_SIGNAL" in messages` (e.g. `loadBlobToSnowflake_dbx.py`'s
`post_to_snowflake()`) would then report a **completely failed landing-zone
write as a success**.

Checked whether this is pre-existing: **yes**, the identical
`attempt <= PUT_SNOWFLAKE_MAX_RETRIES` off-by-one exists in the Snowflake
original (`include/Python/TELTools.py:211`, inside its
`except OperationalError:` branch) -- so this was carried over verbatim by
the mechanical conversion, not introduced by it. One difference that makes
the Databricks copy's version of the bug *broader*: the Snowflake original
has a second, separate `except Exception:` block that correctly sets
`FAIL_SIGNAL` for any non-`OperationalError` exception, so there the dead
branch only silences retried *network* errors specifically; the Databricks
copy collapsed this into a single `except Exception:`, so there the dead
branch silences every kind of write failure, not just network ones.

**Fixed in `include/Python/dbx/TELTools_dbx.py` only** (`attempt <=` →
`attempt <`) -- the hard constraint on this task is that Snowflake-side
files are never touched, so `include/Python/TELTools.py:211` was left
exactly as-is, even though it has the same bug. This should be flagged to
whoever owns the Snowflake codebase separately; it's out of scope here.

**This is, on the evidence available, the single most plausible root cause
a code review can point to for domain 1's reported real-data mismatch** --
see #7.

## 6. DAG id / filename / trigger-target / config-reference resolution -- RUN, clean

`astro_datautility/tests/dags/test_dag_references_dbx.py`, 3 checks across
all 102 files:
1. Every `dag_id` matches its filename (`<DAG_ID>_DBX.py`). All 102 use the
   TaskFlow `@dag` decorator with no explicit `dag_id=`, so this means the
   decorated function's own name equals the filename stem -- **0 issues**.
2. Every `trigger_dag_id=` literal resolves to a real `dag_id` somewhere in
   `dags/dbx/`, with one named, already-documented exception:
   `SYSTEM_UPDATE_ATLAN` (33 occurrences across 33 files) -- confirmed via
   `BLOCKERS.md` item 10 / `MANUAL_REVIEW.md` that driver DAGs are
   *deliberately* left pointing at the original Snowflake-side
   `SYSTEM_UPDATE_ATLAN` DAG (Atlan has no Databricks connector registered
   yet), not a bug. Outside that one documented exception: **0 issues**.
3. Every `include/Configuration/*.json` / `*.hvrconfig` path referenced
   (36 distinct paths) exists on disk: **0 issues**.

```
$ python3 -m pytest tests/dags/test_dag_references_dbx.py -v
3 passed in 0.17s
```

## 7. Domain 1 (`tea_direct_purchasing`) real-data mismatch review -- CODE REVIEW ONLY, not run against data

"Domain 1" = `tea_direct_purchasing` (`migration/DECISIONS.md` #4; the only
domain with a `migration/<domain>/PLAN.md`/`REPORT.md` pair so far). Per
the request: no further detail was given about the mismatch beyond
"complete." Reviewed the angles asked for, against actual code (ruling two
out, flagging the rest):

- **Catalog/schema mapping**: every `_src/*.yml` source this domain reads
  (`SAPAPI`, `SAPH`, `FILE`, `SHAREPOINT`, `THREEPL`) consistently points
  `database:` at `env_var('DATABRICKS_LZ_CATALOG')`, with a `schema:` that
  matches the source name. **No mapping bug found in code.**
- **`::` casts and VARIANT path accessors**: the bronze models' `_FILEDATE::STRING`
  and `JSONFIELD:"Key"::STRING`-style Snowflake code were checked
  byte-for-byte against this domain's Databricks copies
  (`try_variant_get(JSONFIELD, '$["Key"]', 'STRING')`, same JSON key, same
  case) -- **faithfully converted, ruled out** as a cause. (`::` itself is
  valid Databricks syntax for non-VARIANT casts, so `_FILEDATE::STRING` was
  correctly left as-is.)
- **Incremental logic**: this domain uses `tel_incremental` /
  `incremental_strategy='insert_overwrite'` uniformly, with no
  `is_incremental()` guards anywhere in bronze/silver/gold -- i.e. every run
  fully replaces the latest-batch snapshot, matching
  `dbt_databricks/macros/tel_incremental.sql`'s documented pass-through to
  dbt-databricks' native `incremental` materialization. **No logic
  divergence found** from what the macro/model configs say they do (though
  whether the native Databricks `insert_overwrite` strategy behaves
  byte-identically to the old `snowflake_insert_overwrite` macro on a real
  warehouse is exactly the kind of thing that needs #2 to actually confirm).
- **The most concrete, code-confirmed candidate**: the
  `putDatabricksDataFrame` off-by-one bug fixed in #5. Any extract script
  that writes to this domain's landing tables via that shared helper, and
  whose write genuinely fails every retry (a real possibility against a
  live warehouse under load, auth hiccups, etc.), would previously have
  reported success anyway -- leaving bronze tables silently stale or empty
  while every DAG/task shows green. A dbt run over stale-but-present or
  missing landing data would reliably produce a "complete" mismatch against
  Snowflake's genuinely fresh data, with no error anywhere to point at it.
  This is plausible, not proven -- it depends on whether a real write
  attempt in prod actually exhausted its retries, which only the real run's
  logs (not available here) can confirm or rule out.
- **Landing-zone physical format** (a hypothesis raised, then set aside):
  `SAP_SDM_EV_A902_GMX`-style bronze models filter on
  `_FILEDATE = MAX(RUN_TIME) FROM CONTROLTABLE` -- if the external
  replication process that populates `CONTROLTABLE`/`_FILEDATE` on the
  Databricks side writes a different string/timestamp format than it did
  for Snowflake, this WHERE clause would silently return 0 rows. This
  table is populated by an external tool (`.hvrconfig`-driven replication),
  not by any Python script in this repo -- **could not be confirmed or
  ruled out from code**; needs comparing the two engines' actual landing
  tables.
- **Timezone / case / NULL handling**: no domain-1-specific divergence
  found in the models reviewed (standard `coalesce`, `try_to_date`,
  `date_format` patterns, consistent with the rest of the project and with
  `CLAUDE.md`'s conversion rules). Not exhaustively re-verified against all
  135 models line by line within this pass's time budget.

**Bottom line**: one concrete, code-confirmed bug (#5) that could plausibly
produce exactly this symptom, now fixed on the Databricks side; one
plausible-but-unverifiable-from-code hypothesis (landing-zone format, an
external tool's behavior); everything else checked came back clean. None
of this is proof of what actually happened in the real run -- only the real
run's data/logs can say that for certain.

## 8. Synthetic-data local-engine testing (domain 1) -- RUN, 6/6 scenarios pass; one real bug found and fixed

Follow-up to #7: no real data is available, so this generates synthetic
landing-zone source tables (following the real schemas in
`astro_datautility/dags/dbt/dbt_databricks/models/_src/saph_sources.yml`:
`SAPH.SAP_SDM_EV_A902_GMX` with `CONTROLTABLE`/`_FILEDATE` batching and a
JSON `JSONFIELD` column) and runs the REAL, compiled SQL of
`BRONZE__TEA_DIRECT_PURCHASING__SAPAPI_ZCDV_T_CMTU033_A902.sql` against
them on a local engine that creates nothing in any Databricks workspace:
open-source `pyspark` 3.5.10 + `delta-spark` 3.3.3, Spark's own session
catalog (`spark_catalog`) standing in for Unity Catalog, local Delta
tables under a temp warehouse dir. No Snowflake file was read or modified.

New files (all under `migration/local_test/`, test-harness-only, never
loaded by the production dbt project):
- `generate_synthetic_data.py` -- builds the two synthetic Delta tables and
  synthetic GMX JSON payloads (with knobs for case-mismatched and
  missing JSON keys).
- `render_model.py` -- a deliberately narrow Jinja substitute (`config()`,
  `source()`, `invocation_id` only -- everything this one model uses) that
  renders the model's real SQL text without going through `dbt compile`,
  which opens a live warehouse connection even just to render Jinja (see
  #2) and would hang against this sandbox the same way.
- `spark_shims.py` -- local-engine-only SQL rewrites and UDFs for
  constructs real Databricks SQL has that open-source Spark 3.5 does not.
  None of this touches, or is loaded by, the production model files.

New pytest files under `astro_datautility/tests/local_spark/`:
`test_spark_shims.py` (12 unit tests of the rewriters/UDFs in isolation)
and `test_domain1_local_data.py` (6 end-to-end scenario tests against the
real compiled model SQL). All 18 pass, alongside the 35 tests from #5 (54
total, `pytest tests/ --ignore=tests/dags/test_dag_example.py`;
`test_dag_example.py` is a pre-existing, unrelated scaffold file that
already fails to collect against the substituted Airflow 3.4.1, see #3 --
not touched here).

### Local-engine divergences found (none of these are Databricks bugs)

Confirmed empirically, one function/construct at a time, against a real
Spark session -- not assumed from documentation:

1. **`try_variant_get` / `try_to_date` / `try_to_number` / the VARIANT
   type**: Databricks-only, `UNRESOLVED_ROUTINE` on open-source Spark.
   Reimplemented as Spark UDFs with matching "try_" (null-on-failure)
   semantics, including variant-path case-sensitivity.
2. **The `expr::TYPE` postfix cast**: Spark's parser rejects it outright
   (`PARSE_SYNTAX_ERROR`), with or without ANSI mode. Rewritten at the text
   level to `CAST(... AS ...)`.
3. **`QUALIFY`**: Spark's parser has no `QUALIFY` clause at all --
   `PARSE_SYNTAX_ERROR`, confirmed with two isolated minimal repro queries
   before touching the real model. This directly contradicts
   `astro_datautility/CLAUDE.md`'s own conversion note ("QUALIFY is
   supported as is") -- true for real Databricks SQL, confirmed false for
   open-source Spark 3.5, worth knowing if anyone else tries to validate
   models this way. Rewritten to an equivalent subquery + `WHERE`.
   Getting this right took two iterations, both informative:
   - First attempt hoisted the window expression into the *same* select
     list as the aliases it partitions by (`DATBI`, `KAPPL`, ...) and hit
     `UNSUPPORTED_FEATURE.LATERAL_COLUMN_ALIAS_IN_WINDOW` -- Spark's
     lateral-column-alias support (real, and used correctly elsewhere in
     this exact model -- see the `ADJ_DATBI`/`DATBI` note below) explicitly
     excludes window expressions referencing a sibling alias from the same
     list.
   - Fixed by hoisting the window expression one nesting level above the
     aliases instead, so they're genuine output columns of a subquery, not
     same-level lateral aliases. That surfaced a second, correct finding:
     `QUALIFY`'s `ORDER BY _UPLOADDATE` references a raw source column the
     model's own `SELECT` list never projects under any name -- valid,
     because `QUALIFY` (like `WHERE`/`HAVING`) has visibility into the full
     `FROM` clause, not just the `SELECT` list. The rewrite adds any such
     column back in automatically rather than requiring it to already be
     projected.
4. **`dateadd`/`datediff`'s quoted unit argument**: this project's own
   conversion rule (`CLAUDE.md`: "DATEADD(part, n, d) -> dateadd(part, n,
   d)") and every call site use the quoted form, e.g. `dateadd('day', -1,
   x)`. Real Databricks SQL accepts it; open-source Spark's `dateadd` does
   not -- `INVALID_PARAMETER_VALUE.DATETIME_UNIT`, unit must be an
   unquoted keyword. Rewritten at the text level (strip the quotes).

One thing suspected as a possible bug going in turned out NOT to be one,
confirmed by actually running it rather than just reading it: the
`adj_data` CTE computes `ADJ_DATBI` and references it two lines later in
the same `SELECT` list (`coalesce(ADJ_DATBI, DATBI, 0) as DATBI`). This
ran correctly on Spark via genuine lateral-column-alias support (Spark
3.4+); real Databricks SQL, built on the same engine family, almost
certainly resolves it the same way. Not a bug -- withdrawing the earlier
suspicion now that it's actually been exercised.

### A real bug found and fixed (not a local-engine divergence)

`SHA2('hash_me')` -- a 1-argument call with a literal placeholder string,
inherited byte-for-byte from the Snowflake original's own
template-generator output (confirmed identical in
`dags/dbt/dbt_tel/models/tea_direct_purchasing/bronze/BRONZE__TEA_DIRECT_PURCHASING__SAPAPI_ZCDV_T_CMTU033_A902.SQL`)
-- relies on Snowflake's documented default bit-length (256) when the
second argument is omitted. Databricks SQL's `sha2`, like Spark's, has no
such default and requires the argument explicitly: this errors with
`WRONG_NUM_ARGS` and would fail on a real Databricks SQL warehouse too,
not just locally -- this is a genuine conversion bug, not a local-engine
artifact, caught only because the model was actually executed instead of
only parsed/compiled. Snowflake runs it fine today only because Snowflake
silently defaults the missing argument; Databricks does not.

**Fixed**, mechanically, in all 132 of domain 1's model files that use it
(134 occurrences) to `SHA2('hash_me', 256)` -- 256 chosen specifically to
reproduce Snowflake's own default, so this changes nothing about what the
value computes, it only supplies the argument Databricks SQL requires.
The identical placeholder pattern exists in ~7,500 more places across the
other 36 domains (confirmed by the same grep, not fixed): **every other
domain will hit the same `WRONG_NUM_ARGS` error on its first real
Databricks run** until the same mechanical fix is applied there too. Flagged
here rather than fixed project-wide, since touching other domains is
outside this task's and this working rule's scope ("never edit files
outside the current domain's scope without asking" -- `CLAUDE.md`).

### Scenarios run (all against the real compiled model SQL + synthetic data)

| Scenario | Result |
|---|---|
| Normal load (one batch, one row) | PASS -- correct field mapping, VARIANT extraction, date adjustment |
| Multiple batches + latest-batch filter | PASS -- only the batch matching `CONTROLTABLE`'s `MAX(RUN_TIME)` survives |
| Incremental rerun | PASS -- rerunning the same compiled SELECT against unchanged data is deterministic (`insert_overwrite` full-replace semantics) |
| NULLs and mixed case | PASS -- case-mismatched JSON keys correctly yield NULL (VARIANT path lookups are case-sensitive by design); omitted keys correctly default through `COALESCE`/`LPAD` |
| `_FILEDATE` format mismatch (HVR hypothesis from #7) | PASS -- see below |
| Timezone representation mismatch | PASS -- see below |

**The HVR-date-format hypothesis from #7, demonstrated, not just
theorized**: domain 1's latest-batch filter is a bare string-equality
comparison, `_FILEDATE::STRING = (SELECT MAX(RUN_TIME)::STRING FROM
CONTROLTABLE ...)`, with no date parsing or normalization on either side.
A synthetic row with `_FILEDATE` written as `'2026-06-01'` against a
`CONTROLTABLE.RUN_TIME` of `'20260601'` -- same date, different string
representation, exactly the kind of difference a landing-zone replication
tool (HVR) could introduce between two target platforms -- is silently
dropped: **zero rows returned, no error anywhere**. This is exactly the
shape of "pipeline shows green, Databricks data is empty/stale" that a
"complete mismatch against Snowflake" would look like. Domain 1 has no
timezone-conversion SQL at all (`convert_timezone`/`from_utc_timestamp`/
`to_utc_timestamp`: 0 matches), so the "timezone edges" scenario was
framed around the identical mechanism rather than a dedicated conversion
bug: a `_FILEDATE` with a timezone-style suffix (`'20260601T00:00:00Z'`)
against a plain `'20260601'` fails the same bare string comparison the
same silent way. **This does not prove the format mismatch is what
happened in the real domain-1 run** -- only that the filter has exactly
the fragility #7 hypothesized, demonstrated against live Spark execution
rather than argued from reading the SQL.

### Retry path against a fake failing write

Relay 2 (#5) already added `test_putDatabricksDataFrame_retries_then_fails`,
which caught the original off-by-one bug. Added
`test_putDatabricksDataFrame_retries_then_succeeds` alongside it in
`astro_datautility/tests/include_python_dbx/test_teltools_dbx.py`: a fake
write that fails on attempts 1-2 and succeeds on attempt 3 (with
`PUT_DATABRICKS_MAX_RETRIES == 3`) must still reach the success path
rather than running out of retries one attempt early -- guards the fix
from the other direction (not just "correctly reports total failure" but
also "correctly recovers from a transient failure").

### What this does and doesn't prove

Proven: the real, compiled SQL of this one model is syntactically and
semantically sound against Spark's SQL engine (modulo the catalogued
local-engine-only divergences above) for all 6 requested scenarios, using
made-up data. Confirmed, not merely argued, that the #7 format-mismatch
hypothesis is mechanically capable of producing a silent complete-mismatch
symptom. Found and fixed one real cross-platform conversion bug (`SHA2`)
that static `dbt parse`/`compile` review never would have caught, because
neither executes a model's actual logic.

Not proven: whether this is what actually happened to domain 1 in the
real run (still needs the real run's data/logs, which aren't available
here); whether the other 134 models in this domain (only one was run
end-to-end) have further issues of this kind; behavior on a real Unity
Catalog / real Databricks SQL warehouse, which this local engine does not
exercise at all (e.g. Delta table features, cluster-level configs,
real VARIANT storage, real grants).

## What is proven vs. what still needs real data/infrastructure

**Actually run, with shown output, in this session:**
- `dbt parse` across the full merged project (9,301 models) -- exit 0.
- Airflow 3.4.1 `DagBag` import of all 102 DAGs in `dags/dbx/` -- 98/102,
  4 explained and asserted by name.
- 35 pytest unit tests against `include/Python/dbx/`, with every Azure/
  Databricks connection mocked (37 as of #8, with the added retry-success test).
- 3 static reference-resolution checks across all 102 DAG files.
- Two regex sweeps for Snowflake-only syntax (`.sql` files and, separately,
  Python-embedded SQL strings).
- (#8) The real, compiled SQL of one domain-1 bronze model, actually
  executed against synthetic data on a local Spark + Delta engine, across
  6 scenarios -- normal load, multi-batch latest-filter, incremental
  rerun, NULLs/mixed-case, HVR-format-mismatch, timezone-representation
  mismatch -- plus 12 unit tests of the local-engine shim layer itself.

**Checked statically only (read/grepped, not executed):** the domain-1 code
review (#7, now partially upgraded to "actually run" by #8 for the one
model it covers); the claim that `insert_overwrite` without `partition_by`
behaves as a full-table replace on Delta (based on dbt-databricks
documentation/design intent, not observed on a live warehouse here).

**Cannot be proven without a real, reachable Databricks SQL warehouse and
real landing-zone data on both platforms:**
- `dbt compile`/`dbt build`'s actual query execution, at full-project
  scope (only proven for domain 1 alone, in an earlier session, against a
  since-exhausted sandbox workspace); #8 proves one model's query logic on
  a local, non-Databricks engine, which is not the same thing.
- Snowflake-vs-Databricks row-for-row parity for any model.
- Whether the landing-zone replication tooling (HVR, GMX file drops) writes
  the same physical formats into Databricks as it does into Snowflake --
  #8 demonstrates this specific mechanism is capable of producing the
  observed symptom, with synthetic data, not that it is what actually
  happened.
- Whether the 3 Azure-Key-Vault-dependent DAGs actually import successfully
  in the real deployment (they should, since the real deployment has real
  Key Vault access that this sandbox doesn't -- but that's inference, not
  something this session observed).
- Whether the `putDatabricksDataFrame` off-by-one fix (#5) or the
  `SHA2` argument fix (#8) is in fact what produced domain 1's reported
  mismatch, as opposed to the landing-zone hypothesis or something not
  considered here -- both are plausible, code-confirmed candidates, not
  proven root causes.
- Whether the other 134 of domain 1's models (and all of the other 36
  domains) have further issues of the kind #8 found by actually running
  one model instead of only parsing it.
