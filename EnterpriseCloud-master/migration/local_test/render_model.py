"""Render a dbt_databricks model's real SQL file for direct execution on a
local Spark session, without going through dbt's compile step (which opens
a live warehouse connection even for Jinja-only rendering -- see
migration/TESTING_REPORT.md #2). This renders the exact same model text a
real `dbt compile` would produce for the handful of Jinja calls these
models actually use: `{{ config(...) }}` (dropped -- materialization
config, irrelevant to running the SELECT once), `{{ source(ns, tbl) }}`
(resolved to the literal 3-level `spark_catalog.ns.tbl` address used by the
local test schema), and `{{ invocation_id }}` (a fixed test string).

This is NOT a general dbt Jinja renderer -- it only understands exactly
these three constructs, which is everything
BRONZE__TEA_DIRECT_PURCHASING__SAPAPI_ZCDV_T_CMTU033_A902.sql (the model
this harness targets) uses. If a model used anything else (a macro call,
a ref(), a for-loop), this would need extending or the real dbt renderer
would need to be used instead.
"""
import re


_CONFIG_BLOCK = re.compile(r"\{\{\s*config\(.*?\)\s*\}\}", re.DOTALL)
_SOURCE_CALL = re.compile(r"\{\{\s*source\(\s*'([^']+)'\s*,\s*'([^']+)'\s*\)\s*\}\}")
_INVOCATION_ID = re.compile(r"\{\{\s*invocation_id\s*\}\}")


def render_model_text(raw_sql: str, catalog: str = "spark_catalog", invocation_id: str = "local-test-invocation") -> str:
    sql = _CONFIG_BLOCK.sub("", raw_sql)
    sql = _SOURCE_CALL.sub(lambda m: f"{catalog}.{m.group(1)}.{m.group(2)}", sql)
    sql = _INVOCATION_ID.sub(invocation_id, sql)
    return sql


def render_model_file(path: str, catalog: str = "spark_catalog", invocation_id: str = "local-test-invocation") -> str:
    with open(path, encoding="utf-8") as f:
        return render_model_text(f.read(), catalog=catalog, invocation_id=invocation_id)
