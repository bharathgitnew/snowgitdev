# ----------------------------------------------------------------------
# Databricks conversion of cancelPrefectFlow.py (astro_datautility/CLAUDE.md).
# Mechanical conversion only: TELTools calls now go through
# include/Python/dbx/TELTools_dbx.py (Unity Catalog / databricks-sql-connector)
# instead of TELTools.py (Snowflake). SNOWFLAKE_LZ -> DATABRICKS_LZ_CATALOG.
# SNOWFLAKE_ENV is left as-is: it only selects a deployment tier (DEV/QA/PROD),
# it names no Snowflake resource.
# NOT exercised against a live Databricks warehouse -- see migration/BLOCKERS.md.
# The Snowflake original (cancelPrefectFlow.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
import sys
import prefect
import include.Python.dbx.TELTools_dbx as TT
import ast

def main(prefect_flow):
     #Pass the API Key for Prefect Connection from Key Vault
    prefect_api_key=TT.getAzureSecret('PREFECT-API-KEY').value
    client=prefect.Client(api_key=prefect_api_key)
    # create flow run from version_group_id
    print('Cancelling flow run...')
    status = client.cancel_flow_run(flow_run_id=prefect_flow)
    print('Flow Run Status:'+ status)


if __name__ == "__main__":
    args = sys.argv[1:]
    prefect_flow:str = args[0]
    print("Cancelling Prefect flow: " + prefect_flow)
    # set vars, call main
    main(prefect_flow)