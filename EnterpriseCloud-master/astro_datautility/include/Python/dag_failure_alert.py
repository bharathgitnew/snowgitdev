"""Shared on_failure_callback for the Databricks (_DBX) DAGs.

No Snowflake DAG in this project wires up failure alerting today (there is
nothing to port), and no alert destination (Slack webhook, distro list,
PagerDuty service, etc.) has been decided yet -- see migration/BLOCKERS.md.
Until that's decided, this logs a structured error so the failure is at
least visible in the task log and picked up by whatever already watches
Airflow's own logs, and gives one place to wire up a real notification once
a destination is chosen.
"""
import logging

logger = logging.getLogger("airflow.task")


def on_failure_alert(context):
    dag_id = context["dag"].dag_id
    task_id = context["task_instance"].task_id
    execution_date = context.get("execution_date") or context.get("logical_date")
    exception = context.get("exception")

    logger.error(
        "DAG FAILURE dag_id=%s task_id=%s execution_date=%s exception=%s",
        dag_id,
        task_id,
        execution_date,
        exception,
    )
