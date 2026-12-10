import os
import json
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from include.Python.dbt_run_operator import create_dbt_task
import include.Python.dbx.TelTools_SQLServer_dbx as tts


# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_SUPPLIER.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - uses the legacy create_dbt_task helper (dbt_run_operator.py), which
#     targets dbt_project (Snowflake-only, no Databricks port) -- left unconverted
# The Snowflake original (DRIVER_SUPPLIER.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']

logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    exectuion_schedule="0 3,12 * * *"
    retry_value=3
else:
    exectuion_schedule=None
    retry_value=0

def extract_table_names():
    with open('/usr/local/airflow/include/Configuration/TelTools_SQLServer_SUPPLIER_Extract.json') as f:
        data=json.load(f)
    return [dataset["table"] for dataset in data["SUPPLIER"].values()]

@dag(
    start_date=datetime(2025, 9, 1, tz="America/Chicago"),
    schedule=exectuion_schedule,
    catchup=False,
    doc_md=__doc__,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["supplier"],
)
def DRIVER_SUPPLIER_DBX():
    
    SUPPLIER_DBT = create_dbt_task(
        **{
            "Base_directory" : os.path.dirname(__file__),
            "model_name":"tag:supplier --exclude pub.*",
            "task_id" : "SUPPLIER_DBT"
        }
    )

    @task(
        map_index_template="{{ SUPPLIER_CUSTOM_MAP_INDEX }}",
        max_active_tis_per_dag=3
    )
    def EXTRACT_SUPPLIER(file_path, table_name):
        from airflow.operators.python import get_current_context

        context = get_current_context()
        context["SUPPLIER_CUSTOM_MAP_INDEX"] = "Extract: " + str(table_name)
        logger.info("Started EXTRACT_SUPPLIER")
        tts.main(file_path, table_name)
        logger.info("Completed EXTRACT_SUPPLIER")

    EXTRACT_TABLES = EXTRACT_SUPPLIER.partial(file_path='/usr/local/airflow/include/Configuration/TelTools_SQLServer_SUPPLIER_Extract.json').expand(table_name=extract_table_names())

    EXTRACT_TABLES >> SUPPLIER_DBT

DRIVER_SUPPLIER_DBX()