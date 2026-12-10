import os
import json
import logging
from pathlib import Path
from pendulum import datetime

from airflow.decorators import dag
from airflow.operators.bash import BashOperator
from include.Python.dag_failure_alert import on_failure_alert

ENV_CONFIG_PATH = r"/usr/local/airflow/include/Configuration/TelTools_Environment_DBX.json"

env_vars = {
    k: os.getenv(v)
    for k, v in json.loads(Path(ENV_CONFIG_PATH).read_text()).items()
}

BASE_DIR = os.path.dirname(os.path.dirname(__file__))
DBT_VENV = f"{os.environ['AIRFLOW_HOME']}/dbt_venv_dbx/bin/activate"
DBT_PROJECT = f"{BASE_DIR}/dbt/dbt_databricks"
DBT_PROFILES = f"{DBT_PROJECT}/{env_vars['ASTRO_DEPLOYMENT_NAME']}_PROFILES"

logger = logging.getLogger("airflow.task")

@dag(
    start_date=datetime(2024, 9, 6, tz="America/Chicago"),
    schedule=None,
    catchup=False,
    doc_md=__doc__,
    default_args={"on_failure_callback": on_failure_alert},
    tags=["dbt_new_arch_execution"],
)
def DBT_EXECUTION_NEW_PLATFORM_DBX(model_name: str):

    runtime_env = dict(env_vars)
    runtime_env.update(
        {
            "DBT_VENV": DBT_VENV,
            "DBT_PROFILES": DBT_PROFILES,
            "MODEL_NAME": model_name,
        }
    )

    _command = "{ " + ", ".join([f'{k}: ${k}' for k in env_vars.keys()]) + " }"

    bash_command = (
        "source $DBT_VENV && "
        "dbt deps && "
        "sleep 10 && "
        f'dbt run --profiles-dir $DBT_PROFILES --vars "{_command}" '
        "--select $MODEL_NAME"
    )

    BashOperator(
        task_id="DBT_EXECUTION_NEW_PLATFORM_DBX",
        cwd=DBT_PROJECT,
        env=runtime_env,
        bash_command=bash_command,
    )


DBT_EXECUTION_NEW_PLATFORM_DBX(model_name="BRONZE__TEH_DATA_OPS__KANBANIZE_CARDS")
