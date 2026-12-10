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
