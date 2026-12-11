"""Real Airflow DagBag import test for every DAG in dags/dbx/.

Uses placeholder Databricks/Azure credentials -- no live Databricks
workspace or Azure Key Vault is reached. 4 of the 102 DAGs are expected to
fail import under this test and are asserted as such explicitly, rather
than silently ignored: they import a script that calls
TELTools_dbx.getAzureSecret() at *module level*, which requires a real
Azure Key Vault round-trip. This is not a migration regression -- the exact
same module-level secret-fetch pattern already exists in the Snowflake
originals (getKanbanize.py, getReleaseNotes.py, getWorkItemDetails.py), so
it cannot be made import-safe without diverging from the mechanical
conversion mandate. See the migration report for detail.
"""
import os

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DAGS_DIR = os.path.join(ROOT, "dags", "dbx")

EXPECTED_IMPORT_ERRORS = {
    "SYSTEM_GET_WORK_ITEM_DETAILS_DBX.py",
    "SYSTEM_GET_KANBANIZE_DATA_DBX.py",
    "DRIVER_AZURE_DEVOPS_DBX.py",
    "DRIVER_TEH_DATA_OPS_DBX.py",
}


@pytest.fixture(scope="module")
def dagbag(tmp_path_factory):
    placeholder_env = {
        "AIRFLOW_HOME": str(tmp_path_factory.mktemp("airflow_home")),
        "ASTRO_DEPLOYMENT_NAME": "DEV",
        "DATABRICKS_HOST": "placeholder.cloud.databricks.com",
        "DATABRICKS_HTTP_PATH": "/sql/1.0/warehouses/placeholder",
        "DATABRICKS_CLIENT_ID": "placeholder",
        "DATABRICKS_SECRET": "placeholder",
        "DATABRICKS_CATALOG": "dev_placeholder",
        "DATABRICKS_LZ_CATALOG": "lz_dev_placeholder",
        "DATABRICKS_SCHEMA": "default",
        "SNOWFLAKE_ENV": "DEV",
    }
    saved = {k: os.environ.get(k) for k in placeholder_env}
    os.environ.update(placeholder_env)
    try:
        import sys
        sys.path.insert(0, ROOT)
        from airflow.models.dagbag import DagBag
        yield DagBag(dag_folder=DAGS_DIR, safe_mode=False)
    finally:
        for k, v in saved.items():
            if v is None:
                os.environ.pop(k, None)
            else:
                os.environ[k] = v


def test_all_py_files_are_either_loaded_or_a_known_import_error(dagbag):
    expected_files = {f for f in os.listdir(DAGS_DIR) if f.endswith(".py")}
    loaded_files = {os.path.basename(dag.fileloc) for dag in dagbag.dags.values()}
    errored_files = {os.path.basename(f) for f in dagbag.import_errors}

    untouched = expected_files - loaded_files - errored_files
    assert not untouched, f"files neither loaded nor errored: {untouched}"


def test_import_errors_are_exactly_the_known_azure_keyvault_cases(dagbag):
    errored_files = {os.path.basename(f) for f in dagbag.import_errors}
    assert errored_files == EXPECTED_IMPORT_ERRORS, (
        f"import errors changed: {errored_files}. "
        "If this is a NEW failure, investigate before updating this test. "
        "If one of the known ones now passes (e.g. because real Key Vault "
        "access became available), narrow EXPECTED_IMPORT_ERRORS."
    )
    for f in EXPECTED_IMPORT_ERRORS:
        full_path = next(p for p in dagbag.import_errors if os.path.basename(p) == f)
        assert "AZURE_KEY_VAULT" in dagbag.import_errors[full_path]


def test_dag_count_matches_expectation(dagbag):
    total_files = len([f for f in os.listdir(DAGS_DIR) if f.endswith(".py")])
    assert total_files == 102
    assert len(dagbag.dags) == total_files - len(EXPECTED_IMPORT_ERRORS)
