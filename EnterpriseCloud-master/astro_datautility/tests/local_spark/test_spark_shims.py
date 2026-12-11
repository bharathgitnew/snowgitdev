"""Unit tests for migration/local_test/spark_shims.py's text-level SQL
rewriters -- pure string transforms, no Spark session needed. These are
test-harness-only shims (see spark_shims.py's module docstring); the
production dbt_databricks SQL is never touched by them."""
import os
import re
import sys

PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))  # astro_datautility
REPO_ROOT = os.path.dirname(PROJECT_ROOT)  # EnterpriseCloud-master -- migration/ lives here, a sibling of astro_datautility, not inside it
sys.path.insert(0, os.path.join(REPO_ROOT, "migration", "local_test"))

import spark_shims as shims  # noqa: E402


def test_rewrite_double_colon_casts_bare_identifier():
    assert shims.rewrite_double_colon_casts("_FILEDATE::STRING") == "CAST(_FILEDATE AS STRING)"


def test_rewrite_double_colon_casts_function_call_operand():
    sql = "WHERE _FILEDATE::STRING = (SELECT MAX(RUN_TIME)::STRING FROM t)"
    out = shims.rewrite_double_colon_casts(sql)
    assert out == "WHERE CAST(_FILEDATE AS STRING) = (SELECT CAST(MAX(RUN_TIME) AS STRING) FROM t)"


def test_rewrite_qualify_wraps_window_expr_one_level_up():
    sql = (
        "with source_data as (\n"
        "    select a, b, c from t where x = 1\n"
        "    QUALIFY ROW_NUMBER() OVER (PARTITION BY a ORDER BY b DESC) = 1\n"
        "),\ntransform_data as (select * from source_data)\nselect * from transform_data"
    )
    out = shims.rewrite_qualify(sql)
    assert not re.search(r"(?<!_)\bQUALIFY\b", out, re.IGNORECASE)
    assert "__qualify_expr" in out
    assert "WHERE __qualify_expr= 1" in out
    # the window expression must be computed one level above the aliases
    # it partitions by (see spark_shims.py's module docstring on why a
    # same-level hoist breaks with UNSUPPORTED_FEATURE.LATERAL_COLUMN_ALIAS_IN_WINDOW)
    assert "__qualify_base" in out


def test_rewrite_qualify_preserves_trailing_line_comment_on_last_column():
    """A select-list item ending in a `--` line comment (seen in the real
    target model: `AS UPDATE_DATE -- No Mapping in GMX`) must not swallow
    the comma inserted before the hoisted window expression."""
    sql = (
        "with s as (\n"
        "    select a, b as B -- a trailing comment\n"
        "    from t\n"
        "    QUALIFY ROW_NUMBER() OVER (PARTITION BY B ORDER BY a) = 1\n"
        ")\nselect * from s"
    )
    out = shims.rewrite_qualify(sql)
    # if the comma had been swallowed by the comment, this would be a
    # single run-on select-list item and Spark would reject it; here we
    # just assert the comma survives on its own line, outside the comment.
    assert "-- a trailing comment\n,\n" in out


def test_rewrite_qualify_exposes_raw_columns_not_in_select_list():
    """QUALIFY (like WHERE/HAVING) can reference any column of its FROM
    clause, not just ones named in the SELECT list -- the real target model
    does exactly this (orders by `_UPLOADDATE`, which its SELECT list never
    projects). The rewrite must add it as a passthrough so the hoisted
    window expression can still resolve it."""
    sql = (
        "with s as (\n"
        "    select a from t\n"
        "    QUALIFY ROW_NUMBER() OVER (PARTITION BY a ORDER BY raw_only_col DESC) = 1\n"
        ")\nselect * from s"
    )
    out = shims.rewrite_qualify(sql)
    # raw_only_col must appear as an added passthrough column in the base
    # subquery's select list (not just inside the window expression text).
    base_select = out.split("FROM (", 2)[1]  # the __qualify_base subquery's select list
    assert "raw_only_col" in base_select


def test_rewrite_qualify_does_not_duplicate_already_produced_columns():
    """A column the select list already produces (passthrough or alias)
    must not be added again -- that would create an ambiguous duplicate
    column name one level up."""
    sql = (
        "with s as (\n"
        "    select a, b from t\n"
        "    QUALIFY ROW_NUMBER() OVER (PARTITION BY a ORDER BY b DESC) = 1\n"
        ")\nselect * from s"
    )
    out = shims.rewrite_qualify(sql)
    base_select = out.split("FROM (", 2)[1].split("FROM", 1)[0]
    # 'a' and 'b' are already produced; no extra passthrough of them added.
    assert base_select.count(", a") + base_select.count(",a") <= 1
    assert base_select.count(", b") + base_select.count(",b") <= 1


def test_rewrite_quoted_date_units_strips_quotes():
    assert shims.rewrite_quoted_date_units("dateadd('day', -1, x)") == "dateadd(day, -1, x)"
    assert shims.rewrite_quoted_date_units("datediff('day', a, b)") == "datediff(day, a, b)"
    assert "dateadd(day, -1" in shims.rewrite_quoted_date_units(
        "date_format(dateadd('day', -1, try_to_date(x, 'yyyyMMdd')), 'yyyyMMdd')"
    )


def test_try_variant_get_fn_is_case_sensitive():
    import json
    payload = json.dumps({"MANDT": "100"})
    assert shims.try_variant_get_fn(payload, '$["Mandt"]', "STRING") is None
    assert shims.try_variant_get_fn(payload, '$["MANDT"]', "STRING") == "100"


def test_try_variant_get_fn_missing_key_returns_none():
    import json
    payload = json.dumps({"A": "1"})
    assert shims.try_variant_get_fn(payload, '$["B"]', "STRING") is None


def test_try_to_date_fn_defaults_and_custom_format():
    from datetime import date
    assert shims.try_to_date_fn("2026-06-01") == date(2026, 6, 1)
    assert shims.try_to_date_fn("20260601", "yyyyMMdd") == date(2026, 6, 1)
    assert shims.try_to_date_fn("not a date") is None
    assert shims.try_to_date_fn(None) is None


def test_try_to_number_fn():
    assert shims.try_to_number_fn("123.45") == 123.45
    assert shims.try_to_number_fn("not a number") is None
    assert shims.try_to_number_fn(None) is None


def test_adapt_sql_for_local_spark_applies_all_rewrites():
    sql = (
        "select _FILEDATE::STRING, try_to_date(x, 'yyyyMMdd'), try_to_date(y) "
        "from t QUALIFY ROW_NUMBER() OVER (ORDER BY _FILEDATE) = 1"
    )
    out = shims.adapt_sql_for_local_spark(sql)
    assert "::" not in out
    assert not re.search(r"(?<!_)\bQUALIFY\b", out, re.IGNORECASE)
    assert "try_to_date_2arg(x, 'yyyyMMdd')" in out
    assert "try_to_date_1arg(y)" in out
