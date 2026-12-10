# Checks (definition of done, per domain)

Run these for every domain before calling it done. Paste real command + output into
`migration/<domain>/REPORT.md` — never claim a check passed without showing it.

1. **`dbt parse`** — the domain's models/sources/tests parse with the real
   Databricks workspace reachable. `cd dbt_databricks && dbt parse --no-partial-parse`.
2. **`dbt compile`** — every model and test compiles (full Jinja/SQL render),
   with a live connection attempt to a real SQL warehouse.
3. **`dbt build` (first run)** — materializes the domain's models into the `dev`
   catalog/schema for the first time.
4. **`dbt build` (second run, incremental)** — confirms `tel_incremental` actually
   takes the incremental path on a second run (not a full rebuild every time).
5. **Snowflake parity** — row counts (and, where feasible, key aggregate columns)
   for each converted model match the Snowflake equivalent over the same window.
6. **No Snowflake-only syntax** — `grep -rniE` sweep for
   `\bIFF\(|\bDECODE\(|\bNVL2\(|LISTAGG|LATERAL FLATTEN|PARSE_JSON|CONVERT_TIMEZONE|TO_VARCHAR\(|ZEROIFNULL\(|JSONFIELD:` across the
   domain's converted `.sql`, excluding generated `try_variant_get(...)` output.
   Must return clean.
7. **Python unit tests** — for any converted `include/Python/dbx/` extract
   script, its test suite passes.
8. **DAG import test** — `dags/dbx/<DAG_ID>_DBX.py` imports cleanly (no
   DagBag import errors) in the Astro/Airflow environment.
9. **One end-to-end QA run** — the `_DBX` DAG runs successfully in QA (not DEV,
   not PROD) at least once.
10. **Alerting wired** — `on_failure_callback: on_failure_alert` present in
    `default_args` and actually fires on a forced failure.
11. **Runbook written** — `migration/<domain>/REPORT.md` or a dedicated runbook
    describes how to operate/troubleshoot the domain's `_DBX` pipeline.

## Status for `tea_direct_purchasing` as of this writing

| Check | Status |
|---|---|
| 1. dbt parse | ✅ Passing (exit 0) against the real workspace |
| 2. dbt compile | ✅ Manifest fully built (135 models, 142 tests, 911 sources, 1233 macros); live connection attempt reaches the warehouse but fails on infra grounds — see BLOCKERS.md |
| 3. dbt build (first run) | ❌ Blocked — needs a real target catalog/schema and a working warehouse session, see BLOCKERS.md |
| 4. dbt build (second run) | ❌ Blocked on #3 |
| 5. Snowflake parity | ❌ Not started — needs #3 first |
| 6. No Snowflake-only syntax | ✅ Clean sweep, 0 matches (see REPORT.md) |
| 7. Python unit tests | ❌ Not started — Python extract conversion not started for this domain |
| 8. DAG import test | ❌ Not started — `_DBX` DAG not created yet |
| 9. End-to-end QA run | ❌ Not started |
| 10. Alerting wired | ❌ Not started |
| 11. Runbook written | ⏳ Partial — this file + REPORT.md so far |
