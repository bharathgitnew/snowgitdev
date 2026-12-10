# ----------------------------------------------------------------------
# Databricks conversion of postADOPipelineRun.py (astro_datautility/CLAUDE.md).
# Mechanical conversion only: TELTools calls now go through
# include/Python/dbx/TELTools_dbx.py (Unity Catalog / databricks-sql-connector)
# instead of TELTools.py (Snowflake). SNOWFLAKE_LZ -> DATABRICKS_LZ_CATALOG.
# SNOWFLAKE_ENV is left as-is: it only selects a deployment tier (DEV/QA/PROD),
# it names no Snowflake resource.
# NOT exercised against a live Databricks warehouse -- see migration/BLOCKERS.md.
# The Snowflake original (postADOPipelineRun.py) is untouched and keeps running in prod.
# ----------------------------------------------------------------------
import requests
import json
import base64
import include.Python.dbx.TELTools_dbx as TT
import sys

def main(pipelineID,branch):
    # Define the Azure DevOps organization and project
    ORGANIZATION_URL = 'https://dev.azure.com/tokyoelectron'
    PROJECT_NAME = 'EnterpriseDataWarehouse'

    # Define the pipeline ID and access token
    PIPELINE_ID = pipelineID
    PAT_TOKEN = TT.getAzureSecret("AZURE-DEVOPS-PIPELINES-PAT").value
    BRANCH = branch

    # Define the request URL and headers
    auth = str(base64.b64encode(bytes(':'+PAT_TOKEN, 'ascii')), 'ascii')
    url = f'{ORGANIZATION_URL}/{PROJECT_NAME}/_apis/pipelines/{PIPELINE_ID}/runs?api-version=6.0-preview.1'
    headers = {
        'Content-Type': 'application/json',
        'Authorization': f'Basic {auth}'
    }

    # Define the request body
    body = {
        'resources': {
            'repositories': {
                'self': {
                    'refName': f'refs/heads/{BRANCH}'
                }
            }
        }
    }

    # Send the request to start the pipeline
    response = requests.post(url, headers=headers, data=json.dumps(body))

    # Print the response status code and content
    print(f'Response code: {response.status_code}')
    print(f'Response content: {response.content}')

if __name__ == "__main__":
    args = sys.argv[1:]
    pipelineID:str = args[0]
    branch:str = args[1].lower()
    print("pipelineID: " + pipelineID + ", branch: " + branch)
    main(pipelineID,branch)