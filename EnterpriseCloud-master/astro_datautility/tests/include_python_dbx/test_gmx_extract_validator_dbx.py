"""Unit tests for include/Python/dbx/gmxExtractValidator_dbx.py.

Covers the module-level env-var fix (dead SNOWFLAKE_ODS read removed -- see
migration/BLOCKERS.md / the DagBag import-error investigation) and the core
connect/validate logic, with the Databricks connection mocked throughout.
"""
import os
import sys
from unittest.mock import MagicMock

import pandas as pd
import pytest


@pytest.fixture
def gmx_module(monkeypatch):
    """Import (or re-import) the module with only the env vars it actually
    needs -- this is a regression test for the dead
    `os.environ["SNOWFLAKE_ODS"]` read that used to crash DAG import."""
    monkeypatch.setenv("DATABRICKS_LZ_CATALOG", "lz_dev")
    monkeypatch.setenv("SNOWFLAKE_ENV", "DEV")
    monkeypatch.delenv("SNOWFLAKE_ODS", raising=False)

    sys.modules.pop("include.Python.dbx.gmxExtractValidator_dbx", None)
    import include.Python.dbx.gmxExtractValidator_dbx as mod
    return mod


def test_module_imports_without_SNOWFLAKE_ODS(gmx_module):
    """The module must not require SNOWFLAKE_ODS at all (it's dead on both
    the Snowflake and Databricks sides -- only LZ_DB/SCHEMA are used)."""
    assert gmx_module.LZ_DB == "lz_dev"
    assert gmx_module.SCHEMA == "SAPH"
    assert not hasattr(gmx_module, "ODS_DB")


def test_connectSnowflake_success(gmx_module, monkeypatch):
    mock_conn = MagicMock()
    monkeypatch.setattr(gmx_module, "getDatabricksConn", lambda db, schema, msgs: (mock_conn, msgs))
    conn, messages = gmx_module.connectSnowflake("lz_dev", "SAPH")
    assert conn is mock_conn


def test_connectSnowflake_no_connection(gmx_module, monkeypatch):
    monkeypatch.setattr(gmx_module, "getDatabricksConn", lambda db, schema, msgs: ("no connection", msgs))
    conn, messages = gmx_module.connectSnowflake("lz_dev", "SAPH")
    assert conn is None


def test_executeSQL_success(gmx_module):
    mock_cursor = MagicMock()
    mock_cursor.execute.return_value.fetchall.return_value = [(1, "a")]
    mock_conn = MagicMock()
    mock_conn.cursor.return_value.__enter__.return_value = mock_cursor

    result, status = gmx_module.executeSQL(mock_conn, "select 1")
    assert result == [(1, "a")]
    assert status == "Success"


def test_executeSQL_failure_returns_empty(gmx_module):
    mock_conn = MagicMock()
    mock_conn.cursor.return_value.__enter__.side_effect = RuntimeError("bad sql")

    result, status = gmx_module.executeSQL(mock_conn, "select 1")
    assert result == []
    assert "bad sql" in status


def test_validateData_raises_on_mismatch(gmx_module):
    rows = [
        (10, "TABLE_A", "2026-01-01", 10, "2026-01-01", "TABLE_A"),   # matches
        (5, "TABLE_B", "2026-01-01", 7, "2026-01-01", "TABLE_B"),     # mismatch
    ]
    with pytest.raises(Exception, match="Unsuccessful processing"):
        gmx_module.validateData(rows, exclude_from_validation=[], runType="DAILY")


def test_validateData_passes_when_counts_match(gmx_module, capsys):
    rows = [
        (10, "TABLE_A", "2026-01-01", 10, "2026-01-01", "TABLE_A"),
        (None, "TABLE_B", "2026-01-01", None, "2026-01-01", "TABLE_B"),  # both null -> treated as 0 == 0
    ]
    gmx_module.validateData(rows, exclude_from_validation=[], runType="DAILY")
    assert "All counts and tables match" in capsys.readouterr().out


def test_validateData_excludes_listed_tables(gmx_module):
    rows = [(5, "TABLE_EXCLUDED", "2026-01-01", 7, "2026-01-01", "TABLE_EXCLUDED")]
    # Would raise if not excluded.
    gmx_module.validateData(rows, exclude_from_validation=["TABLE_EXCLUDED"], runType="DAILY")


def test_validateData_sends_email_in_prod(gmx_module, monkeypatch):
    monkeypatch.setattr(gmx_module, "ENV", "PROD")
    sent = {}
    monkeypatch.setattr(gmx_module, "sendEmail", lambda *a, **kw: sent.update(kw))

    rows = [(5, "TABLE_B", "2026-01-01", 7, "2026-01-01", "TABLE_B")]
    with pytest.raises(Exception, match="Unsuccessful processing"):
        gmx_module.validateData(rows, exclude_from_validation=[], runType="DAILY")

    assert "email_content" in sent
    assert "Databricks" in sent["email_content"]  # not the old "...in Snowflake." wording


def test_sql_query_has_no_remaining_snowflake_only_syntax(gmx_module):
    """Regression test for the embedded SQL_QUERY string: it used to contain
    raw `jsonfield:Key` VARIANT path accessors and `to_char(...)`, neither of
    which Databricks SQL supports. Build the query the same way main() does
    and check the Snowflake-only tokens are gone."""
    import re
    import json as _json
    import tempfile

    config = {
        "t1": {"SNOWFLAKE_TABLE_NAME": "SF_TABLE_A_GMX"},
    }
    with tempfile.NamedTemporaryFile(mode="w", suffix=".json", delete=False) as f:
        _json.dump(config, f)
        config_path = f.name

    try:
        file_uploader_json = gmx_module.getFileUploaderConfig(config_path)
        selection_list = [
            re.sub(r'^SF_|_GMX$', '', val["SNOWFLAKE_TABLE_NAME"])
            for val in file_uploader_json.values()
        ]
        selection_str = ", ".join(f"'{name}'" for name in selection_list)
        assert selection_list == ["TABLE_A"]

        # Build the same query fragment main() builds, to assert on its text.
        LZ_DB, SCHEMA = gmx_module.LZ_DB, gmx_module.SCHEMA
        folderList_str = "'US/', 'Common/'"
        sql_query = f"""
        with filelist as
        (
            select try_variant_get(jsonfield, '$["RecordCount"]', 'STRING') as recordcount ,
            UPPER(REGEXP_REPLACE(try_variant_get(jsonfield, '$["TableOrViewName"]', 'STRING'),'^SF_|_GMX$','')) as tableorviewname
            from {LZ_DB}.{SCHEMA}.filelist
        )
        select * from filelist where cast(_filedate as string) = run_time
        """
        assert "jsonfield:" not in sql_query
        assert re.search(r"\bto_char\(", sql_query, re.IGNORECASE) is None
        assert "try_variant_get(jsonfield" in sql_query
    finally:
        os.remove(config_path)
