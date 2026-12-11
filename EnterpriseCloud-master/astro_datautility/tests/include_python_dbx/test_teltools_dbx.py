"""Unit tests for include/Python/dbx/TELTools_dbx.py, the shared Databricks
connection/write helper every converted extract script delegates to.

All Azure and Databricks connections are mocked -- no network calls, no
Databricks workspace actions are taken by this suite.
"""
import json
from unittest.mock import MagicMock, patch

import pandas as pd
import pytest

from include.Python.dbx import TELTools_dbx as tt


# --------------------------------------------------------------------------- #
# getAzureCred / getAzureSecret
# --------------------------------------------------------------------------- #

def test_getAzureCred_raises_without_key_vault_env(monkeypatch):
    monkeypatch.delenv("AZURE_KEY_VAULT", raising=False)
    with pytest.raises(Exception, match="AZURE_KEY_VAULT environment variable failed to load"):
        tt.getAzureCred()


def test_getAzureCred_builds_certificate_credential(monkeypatch):
    monkeypatch.setenv("AZURE_KEY_VAULT", "my-vault")
    monkeypatch.setenv("AZURE_CLIENT_SECRET", "cert-password")
    monkeypatch.setenv("CERTIFICATE_PATH", "/certs/")

    with patch.object(tt, "CertificateCredential") as mock_cred_cls:
        mock_cred_cls.return_value = "mock-credential"
        cred, uri = tt.getAzureCred()

    assert uri == "https://my-vault.vault.azure.net"
    assert cred == "mock-credential"
    mock_cred_cls.assert_called_once_with(
        "8c433003-a081-4dfb-a631-100526250b1a",
        "fc5941f1-3052-4ec6-ad3a-cc19d35818a2",
        "/certs/spntest2024.pfx",
        password="cert-password",
    )


def test_getAzureSecret_fetches_via_secret_client(monkeypatch):
    monkeypatch.setenv("AZURE_KEY_VAULT", "my-vault")
    monkeypatch.setenv("AZURE_CLIENT_SECRET", "cert-password")
    monkeypatch.setenv("CERTIFICATE_PATH", "/certs/")

    mock_secret = MagicMock(value="s3cr3t")
    with patch.object(tt, "CertificateCredential"), \
         patch.object(tt, "SecretClient") as mock_client_cls:
        mock_client_cls.return_value.get_secret.return_value = mock_secret
        secret = tt.getAzureSecret("SOME-SECRET-NAME")

    assert secret.value == "s3cr3t"
    mock_client_cls.return_value.get_secret.assert_called_once_with("SOME-SECRET-NAME")


# --------------------------------------------------------------------------- #
# getDatabricksConn
# --------------------------------------------------------------------------- #

def test_getDatabricksConn_success(monkeypatch):
    monkeypatch.setenv("DATABRICKS_HOST", "host.databricks.com")
    monkeypatch.setenv("DATABRICKS_HTTP_PATH", "/sql/1.0/warehouses/abc")
    monkeypatch.setenv("DATABRICKS_CLIENT_ID", "cid")
    monkeypatch.setenv("DATABRICKS_SECRET", "secret")

    mock_conn = MagicMock(name="databricks-connection")
    with patch.object(tt.databricks_sql, "connect", return_value=mock_conn) as mock_connect:
        conn, messages = tt.getDatabricksConn("dev_catalog", "bronze_schema", [])

    assert conn is mock_conn
    assert any("databricks connection made" in m for m in messages)
    _, kwargs = mock_connect.call_args
    assert kwargs["server_hostname"] == "host.databricks.com"
    assert kwargs["http_path"] == "/sql/1.0/warehouses/abc"
    assert kwargs["catalog"] == "dev_catalog"
    assert kwargs["schema"] == "bronze_schema"


def test_getDatabricksConn_failure_sets_fail_signal(monkeypatch):
    monkeypatch.setenv("DATABRICKS_HOST", "host.databricks.com")
    monkeypatch.setenv("DATABRICKS_HTTP_PATH", "/sql/1.0/warehouses/abc")
    monkeypatch.setenv("DATABRICKS_CLIENT_ID", "cid")
    monkeypatch.setenv("DATABRICKS_SECRET", "secret")

    with patch.object(tt.databricks_sql, "connect", side_effect=RuntimeError("boom")):
        conn, messages = tt.getDatabricksConn("dev_catalog", "bronze_schema", [])

    assert conn == "no connection"
    assert "FAIL_SIGNAL" in messages


# --------------------------------------------------------------------------- #
# putDatabricksDataFrame
# --------------------------------------------------------------------------- #

def test_putDatabricksDataFrame_list_of_dicts_writes_json_string(monkeypatch):
    """The module's own contract (see its docstring): JSONFIELD must be written
    as a STRING (json.dumps per row), never a Snowflake VARIANT."""
    mock_conn = MagicMock()
    monkeypatch.setattr(tt, "getDatabricksConn", lambda db, schema, messages: (mock_conn, messages))

    captured = {}

    def fake_insert(conn, catalog, schema, tableName, df_new):
        captured["df"] = df_new.copy()

    monkeypatch.setattr(tt, "_insert_dataframe", fake_insert)

    rows = [{"a": 1, "b": None}, {"a": 2, "b": "x"}]
    messages = tt.putDatabricksDataFrame(
        "dev_catalog", "bronze_schema", "MY_TABLE", rows, "file.json",
        __import__("datetime").datetime(2026, 1, 1),
    )

    assert any("Insert into databricks completed" in m for m in messages)
    df_new = captured["df"]
    assert list(df_new.columns) == ["_FILENAME", "_FILEDATE", "_UPLOADDATE", "JSONFIELD"]
    # compact_dict() drops None values before json.dumps -- row 0's "b" must be gone.
    assert json.loads(df_new["JSONFIELD"].iloc[0]) == {"a": 1}
    assert json.loads(df_new["JSONFIELD"].iloc[1]) == {"a": 2, "b": "x"}
    assert isinstance(df_new["JSONFIELD"].iloc[0], str)


def test_putDatabricksDataFrame_no_connection_short_circuits(monkeypatch):
    monkeypatch.setattr(tt, "getDatabricksConn", lambda db, schema, messages: ("no connection", messages))
    messages = tt.putDatabricksDataFrame(
        "dev_catalog", "bronze_schema", "MY_TABLE", [{"a": 1}], "file.json",
        __import__("datetime").datetime(2026, 1, 1),
    )
    assert messages == []


def test_putDatabricksDataFrame_retries_then_fails(monkeypatch):
    mock_conn = MagicMock()
    monkeypatch.setattr(tt, "getDatabricksConn", lambda db, schema, messages: (mock_conn, messages))
    monkeypatch.setattr(tt.time, "sleep", lambda seconds: None)  # don't actually sleep in tests

    attempts = {"n": 0}

    def always_fail(conn, catalog, schema, tableName, df_new):
        attempts["n"] += 1
        raise RuntimeError("insert failed")

    monkeypatch.setattr(tt, "_insert_dataframe", always_fail)

    messages = tt.putDatabricksDataFrame(
        "dev_catalog", "bronze_schema", "MY_TABLE", [{"a": 1}], "file.json",
        __import__("datetime").datetime(2026, 1, 1),
    )

    assert attempts["n"] == tt.PUT_DATABRICKS_MAX_RETRIES
    assert "FAIL_SIGNAL" in messages
    mock_conn.close.assert_called_once()


def test_putDatabricksDataFrame_retries_then_succeeds(monkeypatch):
    """A fake failing write that fails once (a transient error) then
    succeeds on retry: demonstrates the retry loop's happy path, not just
    its correct-failure path (test_putDatabricksDataFrame_retries_then_fails
    above). Guards the off-by-one fix at include/Python/dbx/TELTools_dbx.py
    (attempt <= PUT_DATABRICKS_MAX_RETRIES -> attempt <
    PUT_DATABRICKS_MAX_RETRIES): with PUT_DATABRICKS_MAX_RETRIES == 3, a
    write that fails on attempts 1-2 and succeeds on attempt 3 must still
    reach the success branch instead of running out of retries one attempt
    early."""
    mock_conn = MagicMock()
    monkeypatch.setattr(tt, "getDatabricksConn", lambda db, schema, messages: (mock_conn, messages))
    monkeypatch.setattr(tt.time, "sleep", lambda seconds: None)

    attempts = {"n": 0}

    def fail_twice_then_succeed(conn, catalog, schema, tableName, df_new):
        attempts["n"] += 1
        if attempts["n"] < tt.PUT_DATABRICKS_MAX_RETRIES:
            raise RuntimeError("transient write failure")

    monkeypatch.setattr(tt, "_insert_dataframe", fail_twice_then_succeed)

    messages = tt.putDatabricksDataFrame(
        "dev_catalog", "bronze_schema", "MY_TABLE", [{"a": 1}], "file.json",
        __import__("datetime").datetime(2026, 1, 1),
    )

    assert attempts["n"] == tt.PUT_DATABRICKS_MAX_RETRIES
    assert "FAIL_SIGNAL" not in messages
    assert any("Insert into databricks completed" in m for m in messages)
    mock_conn.close.assert_called_once()


# --------------------------------------------------------------------------- #
# _insert_dataframe
# --------------------------------------------------------------------------- #

def test_insert_dataframe_builds_backtick_quoted_insert_and_batches(monkeypatch):
    monkeypatch.setattr(tt, "INSERT_BATCH_SIZE", 2)
    mock_cursor = MagicMock()
    mock_conn = MagicMock()
    mock_conn.cursor.return_value = mock_cursor

    df = pd.DataFrame({"_FILENAME": ["f1", "f2", "f3"], "JSONFIELD": ["{}", "{}", "{}"]})
    tt._insert_dataframe(mock_conn, "dev_catalog", "bronze_schema", "MY_TABLE", df)

    # 3 rows at batch size 2 -> two executemany calls.
    assert mock_cursor.executemany.call_count == 2
    first_call_sql = mock_cursor.executemany.call_args_list[0][0][0]
    assert first_call_sql == (
        "INSERT INTO dev_catalog.bronze_schema.MY_TABLE "
        "(`_FILENAME`, `JSONFIELD`) VALUES (?, ?)"
    )
    first_batch_rows = mock_cursor.executemany.call_args_list[0][0][1]
    assert first_batch_rows == [("f1", "{}"), ("f2", "{}")]


# --------------------------------------------------------------------------- #
# readControlTable
# --------------------------------------------------------------------------- #

def test_readControlTable_with_table_name_returns_scalar(monkeypatch):
    mock_cursor = MagicMock()
    mock_cursor.fetchone.return_value = ("2026-01-01",)
    mock_conn = MagicMock()
    mock_conn.cursor.return_value = mock_cursor
    monkeypatch.setattr(tt, "getDatabricksConn", lambda db, schema, messages: (mock_conn, messages))

    data, messages = tt.readControlTable("dev_catalog", "bronze_schema", "MY_TABLE")

    assert data == "2026-01-01"
    mock_conn.close.assert_called_once()


def test_readControlTable_without_table_name_returns_dict(monkeypatch):
    mock_cursor = MagicMock()
    mock_cursor.fetchall.return_value = [("TABLE_A", "v1"), ("TABLE_B", "v2")]
    mock_conn = MagicMock()
    mock_conn.cursor.return_value = mock_cursor
    monkeypatch.setattr(tt, "getDatabricksConn", lambda db, schema, messages: (mock_conn, messages))

    data, messages = tt.readControlTable("dev_catalog", "bronze_schema", None)

    assert data == {"TABLE_A": "v1", "TABLE_B": "v2"}


def test_readControlTable_connection_failure_returns_zero(monkeypatch):
    monkeypatch.setattr(tt, "getDatabricksConn", lambda db, schema, messages: ("no connection", messages))
    data, messages = tt.readControlTable("dev_catalog", "bronze_schema", "MY_TABLE")
    assert data == 0
