"""Unit tests for include/Python/dbx/loadBlobToSnowflake_dbx.py.

This is a regression suite for the broken `import TELTools as TT` /
`TT.getDatabricksConn(...)` bug found during DagBag testing (the module
imported the Snowflake-named module under a dead alias, while separately
importing the correct module as `tt` and never using it) -- the fix made
every call go through the correctly-imported `tt` alias. The script is dead
code (unreferenced by any DAG on either side), but it's still real code that
can be unit tested with the Databricks connection mocked.
"""
from unittest.mock import MagicMock

import pytest

import include.Python.dbx.loadBlobToSnowflake_dbx as lb


def test_module_has_no_bare_TT_name():
    """Regression test for the fixed bug: there must be no bare `TT` name
    left anywhere in the module's globals/usage -- only the `tt` alias."""
    assert "TT" not in vars(lb)
    assert lb.tt is not None


def test_table_exists_true(monkeypatch):
    mock_cursor = MagicMock()
    mock_cursor.fetchone.return_value = (1,)
    mock_conn = MagicMock()
    mock_conn.cursor.return_value = mock_cursor
    monkeypatch.setattr(lb.tt, "getDatabricksConn", lambda db, schema, msgs: (mock_conn, msgs))

    assert lb.table_exists("lz_dev", "saph", "my_table") is True
    executed_sql = mock_cursor.execute.call_args[0][0]
    assert "TABLE_SCHEMA = 'SAPH'" in executed_sql
    assert "TABLE_NAME = 'MY_TABLE'" in executed_sql
    assert "TABLE_CATALOG = 'LZ_DEV'" in executed_sql


def test_table_exists_false(monkeypatch):
    mock_cursor = MagicMock()
    mock_cursor.fetchone.return_value = (0,)
    mock_conn = MagicMock()
    mock_conn.cursor.return_value = mock_cursor
    monkeypatch.setattr(lb.tt, "getDatabricksConn", lambda db, schema, msgs: (mock_conn, msgs))

    assert lb.table_exists("lz_dev", "saph", "my_table") is False


def test_table_exists_handles_connection_exception(monkeypatch):
    def boom(db, schema, msgs):
        raise RuntimeError("no warehouse")

    monkeypatch.setattr(lb.tt, "getDatabricksConn", boom)
    assert lb.table_exists("lz_dev", "saph", "my_table") is False


def test_post_to_snowflake_success(monkeypatch):
    monkeypatch.setattr(
        lb.tt, "putDatabricksDataFrame",
        lambda *a, **kw: ["putDatabricksDataFrame(): Insert into databricks completed"],
    )
    failure, messages = lb.post_to_snowflake("lz_dev", "saph", "my_table", [{"a": 1}], "f.json", 1)
    assert failure == 0


def test_post_to_snowflake_fail_signal(monkeypatch):
    monkeypatch.setattr(lb.tt, "putDatabricksDataFrame", lambda *a, **kw: ["FAIL_SIGNAL"])
    failure, messages = lb.post_to_snowflake("lz_dev", "saph", "my_table", [{"a": 1}], "f.json", 1)
    assert failure == 1


def test_post_to_snowflake_handles_exception(monkeypatch):
    def boom(*a, **kw):
        raise RuntimeError("write failed")

    monkeypatch.setattr(lb.tt, "putDatabricksDataFrame", boom)
    failure, messages = lb.post_to_snowflake("lz_dev", "saph", "my_table", [{"a": 1}], "f.json", 1)
    assert failure == 1
