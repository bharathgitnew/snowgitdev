import os
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from include.Python.dbt_run_operator import create_dbt_task
import include.Python.dbx.getPowerBILogs_dbx as getPBI

# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_POWERBI.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - uses the legacy create_dbt_task helper (dbt_run_operator.py), which
#     targets dbt_project (Snowflake-only, no Databricks port) -- left unconverted
# The Snowflake original (DRIVER_POWERBI.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']
logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    exectuion_schedule="15 1 * * *"
    retry_value=3
else:
    exectuion_schedule=None
    retry_value=0
@dag(
    start_date=datetime(2024, 9, 6, tz="America/Chicago"),
    schedule=exectuion_schedule,
    catchup=False,
    doc_md=__doc__,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["powerbi"],
)
def DRIVER_POWERBI_DBX(view_name):
    @task
    def EXTRACT_POWERBI_DATA(view_name):
        logger.info("Started EXTRACT_POWERBI_DATA")
        getPBI.main(view_name)
        logger.info("Completed EXTRACT_POWERBI_DATA")
    
    POWERBI_DBT = create_dbt_task(
        **{
            "Base_directory" : os.path.dirname(__file__),
            "model_name":"tag:powerbi --exclude pub.*",
            "task_id" : "POWERBI_DBT"
        }
    )

    EXTRACT_POWERBI_DATA(view_name) >> POWERBI_DBT

DRIVER_POWERBI_DBX(view_name="ALL")