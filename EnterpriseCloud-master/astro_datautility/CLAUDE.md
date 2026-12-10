# Project: EnterpriseCloud — Snowflake to Databricks migration

## Goal
Convert the Astro Airflow project in `astro_datautility/` from Snowflake to Databricks (Unity Catalog, Delta, dbt-databricks), production-ready, one domain at a time.
The Snowflake platform keeps running until cut-over. Never change or break a Snowflake DAG, model or script.

## Repository map
- `dags/` Snowflake DAGs (DRIVER_*, SYSTEM_*, DBT_*). `dags/dbx/` Databricks DAGs.
- `dags/dbt/dbt_tel/`, `dags/dbt/dbt_project/` Snowflake dbt projects. `dags/dbt/dbt_databricks/` (project name `tel_databricks`) is the ONLY target dbt project.
- `include/Python/` Snowflake extract scripts. `include/Python/dbx/` Databricks versions.
- `include/Configuration/` JSON configs (TelTools_*.json, *.hvrconfig). `include/Snowflake/` setup and grant SQL.

## Environments
- Astro deployments: <DEV deployment>, <QA deployment>, <PROD deployment>. `ASTRO_DEPLOYMENT_NAME` selects config blocks.
- Unity Catalog: landing `lz_dev` / `lz_qa` / `lz_prod`; models `<catalog names per layer>`.
- Env vars: DATABRICKS_HOST, DATABRICKS_HTTP_PATH, DATABRICKS_CLIENT_ID, DATABRICKS_SECRET, DATABRICKS_CATALOG, DATABRICKS_LZ_CATALOG, DATABRICKS_SCHEMA.
- Timezone rule: <store UTC, display America/Chicago | keep America/Chicago>.

## Naming rules
- A Databricks DAG keeps the Snowflake DAG id + `_DBX` and lives in `dags/dbx/`. Its file name equals its dag_id.
- A converted model keeps its alias and grain; it goes to `dbt_databricks/models/<domain>/<layer>/`.
- A converted script goes to `include/Python/dbx/` with the same name.

## How to convert dbt SQL (Snowflake -> Databricks SQL)
- TIMESTAMP_NTZ -> TIMESTAMP_NTZ is valid only on DBR 13.3+; otherwise TIMESTAMP. DATETIME -> TIMESTAMP.
- TRY_TO_DATE(x) -> try_to_date(x) or try_cast(x AS DATE); TRY_TO_NUMBER -> try_cast(x AS DECIMAL(p,s)).
- ZEROIFNULL(x) -> coalesce(x, 0); IFF -> if(); DECODE -> CASE; NVL2 -> CASE.
- LISTAGG(x, ',') WITHIN GROUP (ORDER BY y) -> array_join(transform(array_sort(collect_list(struct(y, x))), s -> s.x), ',').
- DATEADD(part, n, d) -> dateadd(part, n, d) or timestampadd; DATEDIFF keeps the part argument (timestampdiff when needed).
- LATERAL FLATTEN(input => col) -> LATERAL VIEW explode(...) or explode/posexplode in a subquery.
- VARIANT / PARSE_JSON / :: casts -> STRING + from_json / variant_get / try_variant_get (never plain cast).
- "QUOTED" identifiers -> `backticks`. `$` in names stays, wrapped in backticks when quoted in Snowflake.
- REGEXP_SUBSTR -> regexp_extract; SPLIT_PART -> split_part (1-based, same); TO_VARCHAR -> cast/date_format.
- CONVERT_TIMEZONE -> from_utc_timestamp / to_utc_timestamp / convert_timezone.
- QUALIFY is supported as is.
- Materializations: `tel_incremental` must use the Delta macro in `dbt_databricks/macros`, never the snowflake_* macros.
- Sources: every `source()` must exist in `dbt_databricks/models/_src/*.yml` pointing at `env_var('DATABRICKS_LZ_CATALOG')`.

## How to convert Python extracts
- Replace Snowflake writes (snowflake.connector, write_pandas, PUT, COPY INTO, Snowflake control tables) with databricks-sql-connector or databricks-sdk writes into lz_<env>.
- Read secrets from Airflow connections or Azure Key Vault; never hard-code.
- Log the response body for any non-200 HTTP answer. Retry only timeouts and 5xx, never 4xx.
- Keep config-driven behaviour: add Databricks targets to the JSON configs per environment instead of new constants.

## How to convert DAGs
- Copy the Snowflake DAG to `dags/dbx/<DAG_ID>_DBX.py`; keep schedule, tags, task order and params.
- Point TriggerDagRunOperator targets to `_DBX` DAGs; point dbt tasks to dbt_databricks via DBT_EXECUTION_NEW_PLATFORM_DBX.
- Add `"on_failure_callback": on_failure_alert` to default_args (include/Python/dag_failure_alert.py).

## Working rules
- Work one domain at a time, in this order: <domain list>.
- Before changing anything in a domain, write `migration/<domain>/PLAN.md`: every DAG, model, source, script and config involved, and what you will do with each.
- Never edit files outside the current domain's scope without asking.
- Never run anything against PROD. Never drop or overwrite tables except your own dev schema.
- After each change, run the checks in `migration/CHECKS.md` and paste their output into `migration/<domain>/REPORT.md`.
- If a check fails twice for the same reason, stop and explain the cause and the options. Do not loop.
- If you need something only a human can give (access, grants, a decision, a missing table), add it to `migration/BLOCKERS.md` and move to work that is not blocked.
- Small commits on branch `migration/<domain>`, one logical change each, message: `<domain>: <what> (<why>)`.
- Never claim something works without showing the command and its output.

## Definition of done for a domain
All checks in `migration/CHECKS.md` green in QA: dbt parse/compile/build, second incremental run, Snowflake parity, no Snowflake-only syntax, Python unit tests, DAG import test, one end-to-end QA run, alerting wired, runbook written.
