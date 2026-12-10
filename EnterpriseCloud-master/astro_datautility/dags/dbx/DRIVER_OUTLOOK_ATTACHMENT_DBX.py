import os
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
import include.Python.dbx.getOutlookAttachment_dbx as GOA


# ----------------------------------------------------------------------
# Databricks conversion of DRIVER_OUTLOOK_ATTACHMENT.py (astro_datautility/CLAUDE.md).
# Extraction into the landing zone is converted (extract-script imports
# point at their include/Python/dbx/*_dbx.py counterparts). The dbt step
# is converted only where it already targeted the NEW_PLATFORM project
# (dbt_tel / dbt_databricks): those trigger_dag_id / create_dbt_task
# calls now point at the _DBX DAGs and helpers.
# NOT converted, left exactly as in the Snowflake original, and flagged
# here rather than guessed at (see migration/BLOCKERS.md):
#   - (nothing -- every dbt/trigger reference in this file was convertible)
# The Snowflake original (DRIVER_OUTLOOK_ATTACHMENT.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
ASTRO_DEPLOYMENT_NAME = os.environ.get('ASTRO_DEPLOYMENT_NAME', 'DEV')

if ASTRO_DEPLOYMENT_NAME == 'PROD':
    execution_schedule = "0 3 * * *"
    retry_value = 3
else:
    execution_schedule = None
    retry_value = 0


@dag(
    start_date=datetime(2026, 2, 2, tz="America/Chicago"),
    schedule=execution_schedule,
    catchup=False,
    default_args={"retries": retry_value, "on_failure_callback": on_failure_alert},
    tags=["outlook_attachment"],
)
def DRIVER_OUTLOOK_ATTACHMENT_DBX(tables=""):
    @task
    def EXTRACT_OUTLOOK_ATTACHMENTS(tables):
        print("Started EXTRACT_OUTLOOK_ATTACHMENTS")
        tables_param = [t.strip() for t in tables.split(',') if t.strip()] if tables else None
        if tables_param:
            print(f"Processing specific tables: {tables_param}")
        result = GOA.main(tables=tables_param)
        print("Completed EXTRACT_OUTLOOK_ATTACHMENTS")
        return result

    EXTRACT_OUTLOOK_ATTACHMENTS(tables)


DRIVER_OUTLOOK_ATTACHMENT_DBX(tables="")
