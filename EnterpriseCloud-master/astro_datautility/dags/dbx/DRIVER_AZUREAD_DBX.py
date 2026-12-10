import os
import json
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from airflow.operators.trigger_dagrun import TriggerDagRunOperator
from include.Python.dbt_run_operator import create_dbt_task

# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_AZUREAD.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - uses the legacy create_dbt_task helper (dbt_run_operator.py), which
#     targets dbt_project (Snowflake-only, no Databricks port) -- left unconverted
# The Snowflake original (DRIVER_AZUREAD.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']

logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    exectuion_schedule="15 0 * * *"
    retry_value=3
else:
    exectuion_schedule=None
    retry_value=0

@dag(
    start_date=datetime(2025, 9, 2, tz="America/Chicago"),
    schedule=exectuion_schedule,
    catchup=False,
    doc_md=__doc__,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["AzureAD"],
)
def DRIVER_AZUREAD_DBX(resource_name):

    AZUREAD_DBT = create_dbt_task(
        **{
            "Base_directory" : os.path.dirname(__file__),
            "model_name":"ods.activedirectory",
            "task_id" : "AZUREAD_DBT"
        }
    )
    
    GET_AZUREAD = TriggerDagRunOperator(
        task_id='GET_AZUREAD',
        trigger_dag_id='SYSTEM_GET_MSGRAPH_DATA_DBX',
        conf={"resource_name": resource_name},
        wait_for_completion=True
    )
    
    GET_AZUREAD >> AZUREAD_DBT

DRIVER_AZUREAD_DBX(resource_name="get_az_active_directory")