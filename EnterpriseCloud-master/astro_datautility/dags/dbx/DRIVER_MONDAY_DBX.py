import os
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
import include.Python.dbx.getMondayDotCom_dbx as GMD

# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_MONDAY.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - (nothing -- every dbt/trigger reference in this file was convertible)
# The Snowflake original (DRIVER_MONDAY.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME = os.environ.get('ASTRO_DEPLOYMENT_NAME', 'DEV')

if ASTRO_DEPLOYMENT_NAME == 'PROD':
    execution_schedule = "30 5 * * *"
    retry_value = 0
else:
    execution_schedule = None
    retry_value = 0


@dag(
    start_date=datetime(2024, 9, 6, tz="America/Chicago"),
    schedule=execution_schedule,
    catchup=False,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["monday"],
)
def DRIVER_MONDAY_DBX(boards="", full_load="false"):
    @task
    def EXTRACT_MONDAY_DATA(boards, full_load):
        print("Started EXTRACT_MONDAY_DATA")
        boards_param = boards if boards else None
        full_load_param = full_load.lower() == "true"
        if boards_param:
            print(f"Processing specific boards: {boards_param}")
        if full_load_param:
            print("Running in FULL LOAD mode")
        result = GMD.run_ingestion(boards=boards_param, full_load=full_load_param)
        print(f"Completed EXTRACT_MONDAY_DATA - {result['total_records']} records loaded")
        return result

    EXTRACT_MONDAY_DATA(boards, full_load)


DRIVER_MONDAY_DBX(boards="", full_load="false")