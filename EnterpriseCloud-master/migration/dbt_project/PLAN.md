# Plan: legacy `dbt_project` -> `dbt_databricks`

## Scope

The legacy Snowflake dbt project at `astro_datautility/dags/dbt/dbt_project/`
(profile `dbt_project`), used by the dbt step of 29 of the 41 non-domain
source-system `DRIVER_*` DAGs (via the `dbt_run_operator.create_dbt_task`
helper, or a literal `trigger_dag_id='DBT_EXECUTION'`/`'DBT_DEPS'`) -- see
`migration/MANUAL_REVIEW.md`. Requested so those 29 driver DAGs can finally
be repointed at a real Databricks target.

Organized by layer (`common`/`ods`/`pub`, not bronze/silver/gold) and, inside
each layer, by source system (`sapo`, `ariba`, `csdpro`, `workday`, ... --
matching the non-domain `DRIVER_*` names, not the 37 business domains).
3,872 model `.sql`/`.SQL` files, 197 YAML files (152 pure doc/test YAML, 45
with `sources:` blocks), 10 custom macros, 1 seed.

## Decisions (made here, not guessed at silently)

1. **No second target project.** Per `CLAUDE.md`, `dbt_databricks`
   (`tel_databricks`) is the ONLY target. Legacy models land inside
   `dags/dbt/dbt_databricks/models/legacy_dbt_project/{common,ods,pub}/<source>/...`,
   preserving the original relative layout file-for-file.
2. **Schema naming**: `<layer>_<source-folder>` lowercased (e.g.
   `ods_sapapi_gmx`, `common_ariba`, `pub_de_finance`) -- the same
   `<layer>_<domain>` convention `migration/DECISIONS.md` already set for the
   37 business domains, just with the legacy project's own folder name
   standing in for the domain name. One `+schema` per folder under a new
   `legacy_dbt_project:` key in `dbt_project.yml`'s `models:` block; no
   `+database` override (inherits the profile's single per-env catalog, same
   as every existing domain entry already does -- this merges what used to be
   3 separate Snowflake databases, `SNOWFLAKE_ODS`/`SNOWFLAKE_COMMON`/
   `SNOWFLAKE_PUB`, the same way the bronze/silver/gold split was already
   merged into one catalog for the domain side).
3. **Materialization: leave `materialized='incremental'` untouched.**
   2,183 of 3,872 models declare it explicitly (vs. the domain side's
   `'tel_incremental'`). Checked `dbt_databricks/macros/tel_incremental.sql`:
   it is *itself* nothing but a thin pass-through to dbt-databricks' own
   built-in `incremental` materialization on the `databricks` adapter. So
   `materialized='incremental'` on this target already runs the identical
   code path `'tel_incremental'` would -- renaming 2,183 files would be a
   no-op change with needless risk, so it isn't done. The `common`/`ods`
   layer default (`+materialized: table`) and `pub` layer default
   (`+materialized: view`) carry over as literal, valid Databricks
   materializations (dropping `+copy_grants: true`, which has no Databricks
   meaning).
4. **Snowflake-only per-model config keys** (`transient=`, `copy_grants=`)
   are left untouched, same precedent as all 3,752 already-converted
   domain models in `dbt_databricks` today: dbt-databricks silently ignores
   unrecognized config keys.
5. **44 files have a per-model `schema=` config override** (a
   case-insensitive re-check found 3 more than an initial case-sensitive
   grep: `SCHEMA='SAPH'`, `SCHEMA = 'SAPH'`, `SCHEMA='de_threepl'`). 43 of
   the 44 are redundant -- they exactly match their own folder's
   layer-level default (e.g. `common/saph/*.SQL` all say `schema='SAPH'`,
   matching `common.saph`'s `+schema: SAPH` in `dbt_project.yml`) -- and are
   stripped during conversion, so the folder-level default (now
   `common_saph`) takes effect instead of a stale bare value that would
   collide with `ods/saph`'s own schema. **1 is a genuine cross-folder
   override, not redundant**: `common/reports/COMMON__REPORTS__CONTRACT_SUMMARY_BILLING_PLAN.sql`
   physically lives in `common/reports/` (own default would be `REPORTS`)
   but deliberately sets `schema='SAPH'`, routing it to a different schema
   than its folder. Stripping it would have silently broken that placement
   -- instead it's rewritten (not stripped) to `schema = 'common_saph'`,
   the correctly-prefixed value matching its actual target schema.
6. **Macros: nothing new to port.** `generate_schema_name.sql` is
   byte-identical to the one already in `dbt_databricks/macros/` (diffed).
   The custom `snowflake_*` incremental-materialization-override macros are
   not needed, for the same reason as decision 3 -- same precedent as the
   domain conversion, which never ported them either. `get_audit_schema.sql`
   has zero callers in either project (checked) -- not ported, matching the
   domain side's precedent of also dropping it.
7. **Packages**: `packages.yml`'s `dbt_utils`/`dbt_expectations` version
   ranges already match this project's `packages.yml` exactly -- no change.
   `dbt_artifacts` (this project's `on-run-end` hook) stays unported, same
   reason as `migration/BLOCKERS.md` item 4 (not a new blocker).
8. **Vars**: `dbt_date:time_zone`/`NullTypeValues` already present in
   `dbt_databricks` with Databricks-appropriate values -- no change needed.
   This project's own scoped var (`vars: dbt_project: kanban_num_sprints: 3`)
   is added as a flat global var (no name collision, and dbt resolves a
   flat var the same way for any model that calls `var('kanban_num_sprints')`).
9. **Sources** (45 YAML files with `sources:` blocks, by underlying
   Snowflake database):
   - **`SNOWFLAKE_LZ`** (the large majority: 44 of 45 files, including every
     per-folder `ods/<source>/_sources.yml`): genuine external-system landing
     tables, same env var `dbt_tel`'s own sources already use -> converted
     to `env_var('DATABRICKS_LZ_CATALOG')`, same as the domain side.
   - **`SNOWFLAKE_LZ_HVR`** (3 blocks, all inside `_sources_temp.yml` plus
     `ods/sapo/_sources.yml`, `ods/baan/_sources.yml`,
     `ods/baan_tee/_sources.yml`): `SAP_ORACLE_LIVE`, `BAAN_ORACLE_LIVE` (the
     same source `dbt_tel` already flags), `BAAN3_ORACLE_LIVE`. Same existing
     placeholder as `migration/BLOCKERS.md` item 3 (pointed at
     `DATABRICKS_LZ_CATALOG`) -- not a new blocker, just a second (third,
     fourth) place it recurs.
   - **`SNOWFLAKE_ODS`/`SNOWFLAKE_COMMON`/`SNOWFLAKE_PUB`** (17 blocks, all
     inside `_sources_temp.yml`): this project referencing its *own*
     other-layer output via `source()` instead of `ref()`. Converted to
     `env_var('DATABRICKS_CATALOG')` + the literal new schema
     (`ods_<folder>`/`common_<folder>`/`pub_<folder>`) -- a real translation
     (now correctly pointing at the schema the corresponding model actually
     lands in), not a placeholder, same approach `migration/BLOCKERS.md`
     item 8 already used for `dbt_tel`'s one cross-domain `source()` case.
     **One exception**: `COMMON__DE_FIELD_SERVICE` (schema `DE_FIELD_SERVICE`
     under `SNOWFLAKE_COMMON`) has no corresponding `models/common/de_field_service/`
     folder and no `dbt_project.yml` config entry -- unlike the other 16
     self-reference blocks, nothing in `dbt_project` itself produces this
     schema (on Snowflake either); it's genuinely externally-populated. The
     chosen target (`common_de_field_service`) is still the mechanically
     correct schema per the naming convention, but no model backs it, so
     it's weaker evidence than the other 16 -- noted here rather than
     implied to be equally solid.
   - **`SNOWFLAKE` (`SNOWFLAKE.ACCOUNT_USAGE`, 1 block)**: the identical
     system source `migration/BLOCKERS.md` item 7 already flags for
     `dbt_tel` (`SF_ACCOUNTUSAGE`/`GRANTS_TO_USERS`) -- same existing
     blocker, not a new one.
   - **`SNOWFLAKE_ADMIN`** (2 blocks, `ADMIN__ACCESSCONTROL`/
     `ADMIN__SECURITY`): genuinely Snowflake-governance-specific
     (`COLUMNMASKDEFINITION`, `SERVICEACCOUNTGRANTDEFINITION`,
     `COMPANYGROUPING`), no Databricks/Unity-Catalog equivalent identified
     -> new flagged blocker (`migration/BLOCKERS.md` item 18), placeholder
     at `DATABRICKS_LZ_CATALOG` so parsing doesn't break.
   - **`SNOWFLAKE_EDW` (`EDW__DE`, 1 block)**: a wholly separate Enterprise
     Data Warehouse, external to both `dbt_tel` and `dbt_project` -> new
     flagged blocker (`migration/BLOCKERS.md` item 19), same placeholder
     treatment.
10. **One YAML quirk**: `ods/kronos/_models.yml` has the same
    `datepart: hours` -> `datepart: hour` fix already applied once for the
    domain conversion (`dbt_expectations`/Databricks' `dateadd` needs the
    singular form).
11. **`+tags` ported verbatim, per folder.** The 29 driver DAGs' dbt steps
    select models by tag (e.g. `"tag:azure_devops common.azure_devpops
    --exclude pub.*"`), so the `legacy_dbt_project:` model-config block in
    `dbt_project.yml` carries each real folder's exact `+tags` value from
    the original `dbt_project/dbt_project.yml` (extracted via PyYAML,
    cross-checked against the real folder set: every folder with a model
    directory has a config entry; 10 of 165 have no `+tags` because the
    original didn't tag them either). Without this, repointing those DAGs'
    selector strings at the merged project would silently match nothing.

## Execution

Reused `migration/tools/convert_dbt_sql.py` unchanged (it's a pure
syntax-level SQL rewriter, no project/domain-specific logic) for all 3,872
model files. YAML files (not touched by that script) are copied with the
targeted substitutions in decision 9 and the fix in decision 10, everything
else verbatim.

## Repoint (done, DAG layer -- follow-on to this port)

Once the legacy project's models, schemas and tags landed inside
`dbt_databricks` (above), the 29 driver DAGs' dbt steps were repointed at
it: `dbt_run_operator.create_dbt_task` import/call sites switched to
`dbt_run_operator_new_platform_dbx.create_dbt_task_dbx` (plus the
`Base_directory` path-depth fix), and literal
`trigger_dag_id='DBT_EXECUTION'`/`'DBT_DEPS'` switched to
`'DBT_EXECUTION_NEW_PLATFORM_DBX'`/`'DBT_DEPS_NEW_PLATFORM_DBX'`. Model
selector strings (`conf={"model_name": ...}` / `model_name=...`) are left
byte-identical -- decision 11's ported `+tags` make them resolve the same
way against the merged project. A 32nd file not in the original 29/2 count
-- `DRIVER_TEA_THREEPL_OPERATIONS_DBX.py`, a domain driver with a live
literal `trigger_dag_id='DBT_EXECUTION'` that an earlier pass missed --
was found by a full post-repoint sweep and fixed the same way. See
`migration/MANUAL_REVIEW.md` and `migration/BLOCKERS.md`,
"Update (legacy dbt_project port)".

## Not in scope here (left exactly as before)

- `getSapR3Data_dbx.py`'s `auto_create_table` gap, the DDL-tooling cluster,
  and `SYSTEM_UPDATE_ATLAN` -- unrelated gaps, untouched by this work.
- No live `dbt parse`/`dbt compile`/`dbt build` was run (no Databricks
  workspace action of any kind, per the standing instruction) -- this is
  syntax-checked and spot-diffed against the originals only, same
  verification gap already noted for the rest of `dbt_databricks`
  (`migration/BLOCKERS.md` item 2).
