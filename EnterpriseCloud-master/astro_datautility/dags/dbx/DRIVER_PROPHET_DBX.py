import os
import logging
import json
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from airflow.operators.python import get_current_context
from include.Python.dbt_run_operator import create_dbt_task
from include.Python.dbx.getCopyFile_dbx import main as PythonCopyFile

# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_PROPHET.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - uses the legacy create_dbt_task helper (dbt_run_operator.py), which
#     targets dbt_project (Snowflake-only, no Databricks port) -- left unconverted
# The Snowflake original (DRIVER_PROPHET.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']

logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    exectuion_schedule="00 1 * * *"
    retry_value=0
else:
    exectuion_schedule=None
    retry_value=0

@dag(
    start_date=datetime(2025, 9, 1, tz="America/Chicago"),
    schedule=exectuion_schedule,
    catchup=False,
    doc_md=__doc__,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["file"],
)
def DRIVER_PROPHET_DBX(config_copy_file):

    @task
    def BUILD_COPY_CONFS(config_copy_file) :
        with open(config_copy_file, 'r') as file:
            data=json.load(file)

        return [
            {
                "config_path": config_copy_file,
                "section": table
            } 
            for table in [
                dataset_key for dataset_key, _ in data["CopyFile"].items()
            ]
        ]

    COPY_CONFIGS = BUILD_COPY_CONFS(config_copy_file)

    @task(
        map_index_template="{{ map_index_copy_file }}",
        max_active_tis_per_dag=4
    )
    def COPY_FILE_PROPHET(config_path, section):
        context = get_current_context()
        context["map_index_copy_file"] = "Extract: " + str(section)
        logger.info(f"Started Copy FIle Section {str(section)}")
        PythonCopyFile(config_path, section)
        logger.info(f"Completed Copy FIle Section {str(section)}")

    PROPHET_DBT = create_dbt_task(
        **{
            "Base_directory" : os.path.dirname(__file__),
            "model_name":"tag:prophet --exclude pub.*",
            "task_id" : "PROPHET_DBT"
        }
    )


    COPY_FILE_PROPHET.expand_kwargs(COPY_CONFIGS) >> PROPHET_DBT

DRIVER_PROPHET_DBX(config_copy_file="/usr/local/airflow/include/Configuration/TelTools_CopyFile_Prophet.json")