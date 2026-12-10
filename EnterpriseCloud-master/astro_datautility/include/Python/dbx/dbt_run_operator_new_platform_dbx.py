"""Databricks counterpart of include/Python/dbt_run_operator_new_platform.py.

Targets dbt_databricks (project name tel_databricks) instead of dbt_tel,
uses the separate dbt_venv_dbx (dbt-databricks adapter, see Dockerfile)
instead of dbt_venv, and reads the smaller Databricks env var set from
TelTools_Environment_DBX.json instead of TelTools_Environment.json --
dbt_databricks models read env_var('DATABRICKS_CATALOG') /
env_var('DATABRICKS_LZ_CATALOG') directly (see migration/DECISIONS.md), so
there's no per-layer database var to carry through like SNOWFLAKE_BRONZE/
SILVER/GOLD on the Snowflake side.
"""
import os
import json
from pathlib import Path
from airflow.operators.bash import BashOperator

ENV_CONFIG_PATH = r"/usr/local/airflow/include/Configuration/TelTools_Environment_DBX.json"


def create_dbt_task_dbx(Base_directory: str, model_name: str, task_id: str = None) -> BashOperator:
    BASE_DIR = Base_directory
    DBT_PROJECT = os.path.join(BASE_DIR, "dbt", "dbt_databricks")
    DBT_VENV = f"{os.environ['AIRFLOW_HOME']}/dbt_venv_dbx/bin/activate"

    env_vars = {
        k: os.getenv(v)
        for k, v in json.loads(Path(ENV_CONFIG_PATH).read_text()).items()
    }

    DBT_PROFILES = f"{DBT_PROJECT}/{env_vars['ASTRO_DEPLOYMENT_NAME']}_PROFILES"

    env_vars.update({
        "DBT_VENV": DBT_VENV,
        "DBT_PROFILES": DBT_PROFILES,
        "MODEL_NAME": model_name,
    })

    _command = "{ " + ", ".join([f'{k}: ${k}' for k in env_vars.keys()]) + " }"

    bash_command = (
        "source $DBT_VENV && "
        "dbt deps && "
        "sleep 10 && "
        f'dbt run --profiles-dir $DBT_PROFILES --vars "{_command}" '
        "--select $MODEL_NAME"
    )

    return BashOperator(
        task_id=task_id or f"dbt_{model_name.lower()}",
        bash_command=bash_command,
        cwd=DBT_PROJECT,
        env=env_vars,
    )


def create_dbt_task_test_dbx(Base_directory: str, model_name: str, task_id: str = None) -> BashOperator:
    BASE_DIR = Base_directory
    DBT_PROJECT = os.path.join(BASE_DIR, "dbt", "dbt_databricks")
    DBT_VENV = f"{os.environ['AIRFLOW_HOME']}/dbt_venv_dbx/bin/activate"

    env_vars = {
        k: os.getenv(v)
        for k, v in json.loads(Path(ENV_CONFIG_PATH).read_text()).items()
    }

    DBT_PROFILES = f"{DBT_PROJECT}/{env_vars['ASTRO_DEPLOYMENT_NAME']}_PROFILES"

    env_vars.update({
        "DBT_VENV": DBT_VENV,
        "DBT_PROFILES": DBT_PROFILES,
        "MODEL_NAME": model_name,
    })

    _command = "{ " + ", ".join([f'{k}: ${k}' for k in env_vars.keys()]) + " }"

    bash_command = (
        "source $DBT_VENV && "
        "dbt deps && "
        "sleep 10 && "
        f'dbt test --profiles-dir $DBT_PROFILES --vars "{_command}" '
        "--select $MODEL_NAME"
    )

    return BashOperator(
        task_id=task_id or f"dbt_{model_name.lower()}",
        bash_command=bash_command,
        cwd=DBT_PROJECT,
        env=env_vars,
    )
