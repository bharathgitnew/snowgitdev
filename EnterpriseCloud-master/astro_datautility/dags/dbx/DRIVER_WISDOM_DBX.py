import os
import json
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from airflow.operators.bash import BashOperator
from airflow.operators.trigger_dagrun import TriggerDagRunOperator

import include.Python.dbx.TelTools_Oracle_dbx as tto

# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_WISDOM.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - trigger_dag_id='DBT_EXECUTION' left unconverted (no Databricks counterpart)
# The Snowflake original (DRIVER_WISDOM.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']

logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    exectuion_schedule="57 1 * * *"
    retry_value=0
else:
    exectuion_schedule=None
    retry_value=0

def extract_table_names():
    with open('/usr/local/airflow/include/Configuration/TelTools_Oracle_Wisdom_Extract.json') as f:
        data=json.load(f)
    return [dataset["table"] for dataset in data["WISDOM"].values()]

@dag(
    start_date=datetime(2025, 9, 1, tz="America/Chicago"),
    schedule=exectuion_schedule,
    catchup=False,
    doc_md=__doc__,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["wisdom"],
)
def DRIVER_WISDOM_DBX():

    WISDOM_DBT = TriggerDagRunOperator(
        task_id='WISDOM_DBT',
        trigger_dag_id='DBT_EXECUTION',
        conf={"model_name": "tag:wisdom common.de_wisdom --exclude pub.*"},
        wait_for_completion=True
        )

    @task(
        map_index_template="{{ wisdom_map_index }}"
    )
    def EXTRACT_WISDOM(file_path, table_name):
        from airflow.operators.python import get_current_context

        context = get_current_context()
        context["wisdom_map_index"] = "Extract: " + str(table_name)
        logger.info("Started EXTRACT_WISDOM")
        tto.main(file_path, table_name)
        logger.info("Completed EXTRACT_WISDOM")

    EXTRACT_TABLES = EXTRACT_WISDOM.partial(file_path='/usr/local/airflow/include/Configuration/TelTools_Oracle_Wisdom_Extract.json').expand(table_name=extract_table_names())

    EXTRACT_TABLES >> WISDOM_DBT

DRIVER_WISDOM_DBX()