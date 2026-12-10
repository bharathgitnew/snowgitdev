import os
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from airflow.operators.trigger_dagrun import TriggerDagRunOperator

# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_TMEA_AZURE_DEVOPS.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - (nothing -- every dbt/trigger reference in this file was convertible)
# The Snowflake original (DRIVER_TMEA_AZURE_DEVOPS.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']
logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    execution_schedule="05 04 * * *"
    retry_value=0
else:
    execution_schedule=None
    retry_value=0
@dag(
    start_date=datetime(2025, 9, 1, tz="America/Chicago"),
    schedule=execution_schedule,
    catchup=False,
    doc_md=__doc__,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["tmea_azure_devops"],
)
def DRIVER_TMEA_AZURE_DEVOPS_DBX(dbt_folder,domainGuid):

    TMEA_AZURE_DEVOPS_EXTRACT = TriggerDagRunOperator(
        task_id='TMEA_AZURE_DEVOPS_EXTRACT',
        trigger_dag_id='SYSTEM_GET_WORK_ITEM_DETAILS_DBX',
        wait_for_completion=True
        )

    TMEA_AZURE_DEVOPS_DBT = TriggerDagRunOperator(
        task_id='TMEA_AZURE_DEVOPS_DBT',
        trigger_dag_id='DBT_EXECUTION_NEW_PLATFORM_DBX',
        conf={"model_name": dbt_folder},
        wait_for_completion=True
        )
    
    TMEA_AZURE_DEVOPS_EXTRACT >> TMEA_AZURE_DEVOPS_DBT

DRIVER_TMEA_AZURE_DEVOPS_DBX(dbt_folder="tag:tmea_azure_devops",domainGuid="584dc17b-59f0-45f7-ab13-e30a67c72da5")