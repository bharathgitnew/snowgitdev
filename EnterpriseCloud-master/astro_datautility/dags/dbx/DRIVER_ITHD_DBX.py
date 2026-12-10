import os
import json
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from include.Python.dbt_run_operator import create_dbt_task

import include.Python.dbx.getITHDFile_dbx as get_ithd
import include.Python.dbx.TelTools_SQLServer_dbx as tts
from include.Python.dbx.getMSGraphData_dbx import main as getMS

# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_ITHD.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - uses the legacy create_dbt_task helper (dbt_run_operator.py), which
#     targets dbt_project (Snowflake-only, no Databricks port) -- left unconverted
# The Snowflake original (DRIVER_ITHD.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']

logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    exectuion_schedule="30 7-22/3 * * *"
    retry_value=0
else:
    exectuion_schedule=None
    retry_value=0


@dag(
    start_date=datetime(2024, 9, 6, tz="America/Chicago"),
    schedule=exectuion_schedule,
    catchup=False,
    doc_md=__doc__,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["ithd"],
)
def DRIVER_ITHD_DBX(previousRun,finalRun,entities):

    @task
    def EXTRACT_ITHD(previousRun,finalRun,entities):
        logger.info("Started EXTRACT_ITHD")
        get_ithd.main(previousRun,finalRun,entities)
        logger.info("Completed EXTRACT_ITHD")

    ITHD_DBT = create_dbt_task(
        **{
            "Base_directory" : os.path.dirname(__file__),
            "model_name": "tag:ithd common.de_helpdesk --exclude pub.*",
            "task_id" : "ITHD_DBT"
        }
    )

    @task
    def EXTRACT_ITHD_SHAREPOINT():
        logger.info("Started SYSTEM_GET_MSGRAPH_DATA")
        getMS("get_list_items","FT_BY_NAME")
        logger.info("Completed SYSTEM_GET_MSGRAPH_DATA")

    [EXTRACT_ITHD(previousRun,finalRun,entities),EXTRACT_ITHD_SHAREPOINT()] >> ITHD_DBT

DRIVER_ITHD_DBX(previousRun="",finalRun="",entities=[])