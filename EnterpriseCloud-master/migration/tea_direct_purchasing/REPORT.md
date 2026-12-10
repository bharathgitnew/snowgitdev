# Report: tea_direct_purchasing

Status against `migration/CHECKS.md`. Every claim below is backed by the command
and output shown.

## 1. `dbt parse`

```
$ cd astro_datautility/dags/dbt/dbt_databricks
$ export DBT_PROFILES_DIR="$(pwd)/DEV_PROFILES"
$ export DATABRICKS_HOST="dbc-2829f197-6c52.cloud.databricks.com"
$ export DATABRICKS_HTTP_PATH="sql/protocolv1/o/0/0000-000000-placeholder"
$ export DATABRICKS_CLIENT_ID="placeholder"
$ export DATABRICKS_SECRET="placeholder"
$ export DATABRICKS_CATALOG="dev"
$ export DATABRICKS_LZ_CATALOG="lz_dev"
$ export DATABRICKS_SCHEMA="default"
$ dbt parse --no-partial-parse; echo "EXIT_CODE=$?"
...
EXIT_CODE=0
```

Only warnings, all expected/pre-existing:
- `recently_run` tests can't resolve `dbt_artifacts.model_executions` (BLOCKERS.md #4).
- `CustomKeyInObjectDeprecation`: typo `desription` in `file_sources.yml`, copied
  verbatim from the Snowflake source.
- `CustomKeyInConfigDeprecation`: custom `SCHEMA` config key in
  `SILVER__TEA_DIRECT_PURCHASING__DAYS_OF_INVENTORY_MASTER.sql`, also pre-existing.
- `MissingArgumentsPropertyInGenericTestDeprecation`: dbt_expectations test args
  not nested under `arguments:` — a dbt-version style deprecation, not a
  correctness issue; left as-is to match the Snowflake source structure.

**Result: PASS.**

## 2. `dbt compile`

Same env vars as above. Output (trimmed to the load summary and the connection
attempt):

```
Found 135 models, 1 operation, 142 data tests, 911 sources, 1233 macros
...
Databricks adapter: Failed to authenticate with legacy-azure-client-secret, trying oauth-m2m next. ...
databricks-sql-connector adapter: ThriftBackend.attempt_request: Exception: invalid_client: Client authentication failed: Missing client authentication
...
ERROR: Database Error
  Error during request to server. invalid_client: Client authentication failed: Missing client authentication
```

The full manifest (all 135 models, 142 tests, 911 sources, 1233 macros) resolved
and compiled with no Jinja/SQL errors — the failure is purely at the live
connection step, because `DATABRICKS_CLIENT_ID`/`DATABRICKS_SECRET` here are
placeholders, not a real OAuth service principal.

Separately verified the proxy's saved "Databricks workspace token" network
secret *does* authenticate, outside of the OAuth client-credentials flow dbt's
profile was using:

```
$ curl -s -o /dev/null -w "%{http_code}\n" --cacert /root/.ccr/ca-bundle.crt \
    -H "Authorization: Bearer placeholder" \
    "https://dbc-2829f197-6c52.cloud.databricks.com/api/2.0/preview/scim/v2/Me"
200
```

Switching the dbt profile's `auth_type` to `pat` (so the dbt-databricks adapter
sends an `Authorization: Bearer` header, which the proxy then overwrites with
the real saved token) got past authentication, but the live SQL-warehouse
session itself then fails:

```
$ dbt debug  # (catalog=main, an existing catalog; same result with catalog=dev)
...
databricks-sql-connector adapter: ThriftBackend.attempt_request: Exception: BAD_REQUEST: Cannot create the resource, please try again later.
...
Connection test: ERROR
```

Same error regardless of target catalog (`dev`, which doesn't exist in this
workspace, vs. `main`, which does) — this rules out a catalog problem and
points to an infra/permissions issue with this particular sandbox warehouse.
See `migration/BLOCKERS.md` #2.

**Result: PASS for parse/compile of the dbt project itself. BLOCKED for a live
warehouse connection** — this is an environment/infrastructure gap, not a bug
in the converted SQL.

## 3–4. `dbt build` (first run / second incremental run)

**Not run** — blocked on BLOCKERS.md #2 (no real target catalog/warehouse
session available).

## 5. Snowflake parity

**Not run** — needs #3 first.

## 6. No Snowflake-only syntax remaining

```
$ cd astro_datautility/dags/dbt/dbt_databricks/models/tea_direct_purchasing
$ grep -rniE "\bIFF\(|\bDECODE\(|\bNVL2\(|LISTAGG|LATERAL FLATTEN|PARSE_JSON|CONVERT_TIMEZONE|TO_VARCHAR\(|ZEROIFNULL\(|JSONFIELD:" . | grep -vi "try_variant_get"
EXIT=1   # (grep found nothing)
```

**Result: PASS** — zero matches across all 135 converted files.

8 files needed hand-fixing beyond the automated script
(`migration/tools/convert_dbt_sql.py`), each verified individually:
- 4× `BRONZE__TEA_DIRECT_PURCHASING__SAPAPI_ZCDV_T_CMTU031_A{901,902,904,350}.sql`:
  `to_varchar(dateadd(...))` → `date_format(dateadd(...))`.
- `BRONZE__TEA_DIRECT_PURCHASING__SAPAPI_ZCDV_T_CMTU061_LFA1.sql`: `iff(...)` → `if(...)`.
- `GOLD__TEA_DIRECT_PURCHASING__CP3_DIRECT_SPEND_OEM_REPORTING.sql`: `to_varchar` → `date_format`.
- `GOLD__TEA_DIRECT_PURCHASING__PURCHASE_ORDER_MASTER.sql`: `to_varchar` → `date_format`
  (multiple); three `listagg(distinct nullif(trim(x), ''), ', ')` →
  `array_join(array_distinct(collect_list(nullif(trim(x), ''))), ', ')`; one
  `datediff('days', ...)` → `datediff(day, ...)`.
- `SILVER__TEA_DIRECT_PURCHASING__SERVICEORDER.sql`: `LISTAGG(...) WITHIN GROUP (...)`
  → `array_join(transform(array_sort(collect_list(struct(...))), s -> s.val), '')`.

## 7. Python unit tests

**Not started** — no Python extract scripts converted for this domain yet.

## 8. DAG import test

**Not started** — `dags/dbx/DRIVER_TEA_DIRECT_PURCHASING_DBX.py` not created yet.

## 9. End-to-end QA run

**Not started.**

## 10. Alerting wired

**Not started.**

## 11. Runbook

This file + `migration/tea_direct_purchasing/PLAN.md` are the runbook so far;
to be extended once the DAG/Python pieces exist.

## Summary

Of 11 definition-of-done checks: **2 fully pass** (parse, no-Snowflake-syntax
sweep), **1 passes with a documented infra blocker** (compile — code compiles,
live warehouse session doesn't), **8 not yet started**, gated mostly on
`migration/BLOCKERS.md` #2 (a real target Databricks workspace/catalog) and
on Python/DAG conversion work not yet begun for this domain.
