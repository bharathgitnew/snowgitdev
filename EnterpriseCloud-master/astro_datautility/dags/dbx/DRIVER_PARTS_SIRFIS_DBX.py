import os
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
import include.Python.dbx.getSirfisParts_dbx as Sirfis
from include.Python.dbx.getMSGraphData_dbx import main as getMS

# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_PARTS_SIRFIS.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - (nothing -- every dbt/trigger reference in this file was convertible)
# The Snowflake original (DRIVER_PARTS_SIRFIS.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']

logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    exectuion_schedule="0 4,12 * * 1-5"
    retry_value=0
else:
    exectuion_schedule=None
    retry_value=0
@dag(
    start_date=datetime(2025, 5, 12, tz="America/Chicago"),
    schedule=exectuion_schedule,
    catchup=False,
    doc_md=__doc__,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["sirfis"],
)
def DRIVER_PARTS_SIRFIS_DBX():
    @task
    def EXTRACT_SIRFIS_DATA():
        logger.info("Started EXTRACT_SIRFIS_PARTS_DATA")
        Sirfis.main()
        logger.info("Completed EXTRACT_SIRFIS_PARTS_DATA")

    
    EXTRACT_SIRFIS_DATA()

DRIVER_PARTS_SIRFIS_DBX()