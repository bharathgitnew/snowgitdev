import os
import json
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from airflow.operators.python import get_current_context
import include.Python.dbx.TelTools_SQLServer_dbx as tts
from include.Python.dbt_run_operator import create_dbt_task

# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_GEM.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - uses the legacy create_dbt_task helper (dbt_run_operator.py), which
#     targets dbt_project (Snowflake-only, no Databricks port) -- left unconverted
# The Snowflake original (DRIVER_GEM.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']

logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    exectuion_schedule="25 1 * * *"
    retry_value=0
else:
    exectuion_schedule=None
    retry_value=0

def extract_table_names():
    with open('/usr/local/airflow/include/Configuration/TelTools_SQLServer_GEM_Extract.json') as f:
        data=json.load(f)
    return [dataset["table"] for dataset in data["GEM"].values()]

@dag(
    start_date=datetime(2024, 9, 6, tz="America/Chicago"),
    schedule=exectuion_schedule,
    catchup=False,
    doc_md=__doc__,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["gem"],
)
def DRIVER_GEM_DBX():

    GEM_DBT = create_dbt_task(
        **{
            "Base_directory" : os.path.dirname(__file__),
            "model_name":"tag:gem --exclude pub.*",
            "task_id" : "GEM_DBT"
        }
    )

    @task(
        map_index_template="{{ gem_map_index }}",
        max_active_tis_per_dag=1
    )
    def EXTRACT_GEM(file_path, table_name):
        context = get_current_context()
        context["gem_map_index"] = "Extract: " + str(table_name)
        logger.info("Started EXTRACT_GEM")
        tts.main(file_path, table_name)
        logger.info("Completed EXTRACT_GEM")

    EXTRACT_TABLES = EXTRACT_GEM.partial(file_path='/usr/local/airflow/include/Configuration/TelTools_SQLServer_GEM_Extract.json').expand(table_name=extract_table_names())

    EXTRACT_TABLES >> GEM_DBT

DRIVER_GEM_DBX()