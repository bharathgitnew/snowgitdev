import os
import logging
from airflow.decorators import dag, task
from pendulum import datetime
from include.Python.dag_failure_alert import on_failure_alert
from airflow.operators.trigger_dagrun import TriggerDagRunOperator
from include.Python.dbx.getSapData_dbx import main as GetSAPData
from airflow.operators.python import PythonOperator
from include.Python.dbx.dbt_run_operator_new_platform_dbx import create_dbt_task_dbx as create_dbt_task, create_dbt_task_test_dbx as create_dbt_task_test


# NOTE (Databricks conversion): the dbt-execution path, any TelTools_SQLServer-
# based extract, and this file's own extract-script import(s) are pointed at
# their dbx counterparts (the extract scripts were converted in a later pass
# -- see migration/BLOCKERS.md). Any TriggerDagRunOperator target other than
# DBT_EXECUTION_NEW_PLATFORM/DBT_TEST_NEW_PLATFORM or a now-converted SYSTEM_*
# DAG (e.g. SYSTEM_UPDATE_ATLAN) is left pointing at the ORIGINAL Snowflake-side
# DAG: it has no dbx port yet.

ASTRO_DEPLOYMENT_NAME=os.environ['ASTRO_DEPLOYMENT_NAME']

logger = logging.getLogger("airflow.task")

if ASTRO_DEPLOYMENT_NAME=='PROD':
    exectuion_schedule= None # this now runs on mini directly after finance extraction
    # exectuion_schedule= "0 4,12,17,21 * * *"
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
    tags=["teh_finance"],
)
def DRIVER_TEH_FINANCE_DBX(section,record_limit,use_replay_queue,archive_file,extract_type,domainGuid):

    # FINANCE_EXTRACT = TriggerDagRunOperator(
    #         task_id='TEH_FINANCE_EXTRACT',
    #         trigger_dag_id='SYSTEM_GET_SAP_DATA',
    #         conf={"section":section,"record_limit":record_limit,"use_replay_queue":use_replay_queue,"archive_file":archive_file,"extract_type":extract_type,},
    #         wait_for_completion=True
    #     )

    # FINANCE_EXTRACT = PythonOperator(
    #     task_id="TEH_FINANCE_EXTRACT",
    #     python_callable=GetSAPData,
    #     op_kwargs={
    #         "section":section,
    #         "record_limit":record_limit,
    #         "use_replay_queue":use_replay_queue,
    #         "archive_file":archive_file,
    #         "extract_type":extract_type,
    #     },
    # )

    # FINANCE_DBT = TriggerDagRunOperator(
    #     task_id='TEH_FINANCE_DBT',
    #     trigger_dag_id='DBT_EXECUTION_NEW_PLATFORM',
    #     conf={"model_name": "tag:finance"},
    #     wait_for_completion=True
    #     )

    FINANCE_DBT = create_dbt_task(
        **{
            "Base_directory" : os.path.dirname(os.path.dirname(__file__)),
            "model_name": "teh_finance",
            "task_id" : "TEH_FINANCE_DBT"
        }
    )

    # FINANCE_DBT_TEST = TriggerDagRunOperator(
    #     task_id='TEH_FINANCE_DBT_TEST',
    #     trigger_dag_id='DBT_TEST_NEW_PLATFORM',
    #     conf={"model_name": "tag:finance"},
    #     wait_for_completion=True
    #     )

    FINANCE_DBT_TEST = create_dbt_task_test(
        **{
            "Base_directory" : os.path.dirname(os.path.dirname(__file__)),
            "model_name": "teh_finance",
            "task_id" : "TEH_FINANCE_DBT_TEST"
        }
    )

    FINANCE_ATLAN_UPLOAD = TriggerDagRunOperator(
        task_id='TEH_FINANCE_ATLAN_UPLOAD',
        trigger_dag_id='SYSTEM_UPDATE_ATLAN',
        conf={"domainGuid": domainGuid},
        wait_for_completion=True
    )

    # FINANCE_EXTRACT >> FINANCE_DBT >> FINANCE_DBT_TEST >> FINANCE_ATLAN_UPLOAD
    FINANCE_DBT >> FINANCE_DBT_TEST >> FINANCE_ATLAN_UPLOAD

DRIVER_TEH_FINANCE_DBX(section="ALL",record_limit="NotTrue",use_replay_queue="NotTrue",archive_file="false",extract_type="finance",domainGuid="3c298dfe-4c51-4745-92e0-145bf1e304d0")