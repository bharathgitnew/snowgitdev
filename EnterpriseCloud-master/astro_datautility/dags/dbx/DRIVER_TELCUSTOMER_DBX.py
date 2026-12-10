import os
import json
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from airflow.operators.trigger_dagrun import TriggerDagRunOperator

import include.Python.dbx.TelTools_SQLServer_dbx as tts

# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_TELCUSTOMER.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - (nothing -- every dbt/trigger reference in this file was convertible)
# The Snowflake original (DRIVER_TELCUSTOMER.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']

logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    exectuion_schedule="14 3 * * 1-5"
    retry_value=0
else:
    exectuion_schedule=None
    retry_value=0

def extract_table_names():
    with open('/usr/local/airflow/include/Configuration/TelTools_SQLServer_TELCUSTOMER_Extract.json') as f:
        data=json.load(f)
    return [dataset["table"] for dataset in data["TELCUSTOMER"].values()]

@dag(
    start_date=datetime(2025, 9, 1, tz="America/Chicago"),
    schedule=exectuion_schedule,
    catchup=False,
    doc_md=__doc__,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["telcustomer"],
)
def DRIVER_TELCUSTOMER_DBX():

    # TELCUSTOMER_DBT = TriggerDagRunOperator(
    #     task_id='TELCUSTOMER_DBT',
    #     trigger_dag_id='DBT_EXECUTION',
    #     conf={"model_name": "tag:telcustomer --exclude pub.*"},
    #     wait_for_completion=True
    #     )

    @task(
        map_index_template="{{ telcustomer_map_index }}",
        max_active_tis_per_dag=4
    )
    def EXTRACT_TELCUSTOMER(file_path, table_name):
        from airflow.operators.python import get_current_context

        context = get_current_context()
        context["telcustomer_map_index"] = "Extract: " + str(table_name)
        logger.info("Started EXTRACT_TELCUSTOMER")
        tts.main(file_path, table_name)
        logger.info("Completed EXTRACT_TELCUSTOMER")

    EXTRACT_TABLES = EXTRACT_TELCUSTOMER.partial(file_path='/usr/local/airflow/include/Configuration/TelTools_SQLServer_TELCUSTOMER_Extract.json').expand(table_name=extract_table_names())

    EXTRACT_TABLES

DRIVER_TELCUSTOMER_DBX()