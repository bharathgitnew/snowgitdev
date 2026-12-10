import os
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from airflow.operators.trigger_dagrun import TriggerDagRunOperator
from include.Python.dbt_run_operator import create_dbt_task

# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_SPO.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - uses the legacy create_dbt_task helper (dbt_run_operator.py), which
#     targets dbt_project (Snowflake-only, no Databricks port) -- left unconverted
# The Snowflake original (DRIVER_SPO.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']

logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    exectuion_schedule="1 0 * * *"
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
    tags=["spo"],
)
def DRIVER_SPO_DBX(resource_name1,resource_name2):

    EXTRACT_SPO_LIST_DATA = TriggerDagRunOperator(
                        task_id='EXTRACT_SPO_LIST_DATA',
                        trigger_dag_id='SYSTEM_GET_MSGRAPH_DATA_DBX',
                        conf={"resource_name":resource_name1},
                        wait_for_completion=True
                    )

    EXTRACT_SPO_FILES_DATA = TriggerDagRunOperator(
                        task_id='EXTRACT_SPO_FILES_DATA',
                        trigger_dag_id='SYSTEM_GET_SHAREPOINT_FILES_DBX',
                        conf={"job_name":resource_name2},
                        wait_for_completion=True
                    )

    SPO_DBT = create_dbt_task(
        **{
            "Base_directory" : os.path.dirname(__file__),
            "model_name":"tag:sharepoint --exclude pub.*",
            "task_id" : "SPO_DBT"
        }
    )

    [EXTRACT_SPO_LIST_DATA,EXTRACT_SPO_FILES_DATA] >> SPO_DBT

DRIVER_SPO_DBX("get_list_items","ALL")