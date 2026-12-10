import os
import json
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from airflow.operators.bash import BashOperator
from include.Python.dbx.gmxExtractValidator_dbx import main as gmxTest
from airflow.operators.trigger_dagrun import TriggerDagRunOperator

ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']

logger = logging.getLogger("airflow.task")

@dag(
    default_args={"on_failure_callback": on_failure_alert},
    start_date=datetime(2025, 9, 1, tz="America/Chicago"),
    schedule=None,
    catchup=False,
    doc_md=__doc__,
    tags=["gmx_extract_validator"],
)
@task
def SYSTEM_GMX_EXTRACT_VALIDATOR_DBX(runType):
    logger.info("Started SYSTEM_GMX_EXTRACT_VALIDATOR")
    gmxTest(runType)
    logger.info("Completed SYSTEM_GMX_EXTRACT_VALIDATOR")

SYSTEM_GMX_EXTRACT_VALIDATOR_DBX(runType="DAILY")