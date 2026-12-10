"""Databricks counterpart of include/Python/TELTools.py.

Snowflake-write functions (getSnowFlakeConn, putSnowflakeDataFrame,
loadControlTable) are replaced with Databricks equivalents that write into
DATABRICKS_LZ_CATALOG via databricks-sql-connector, using the same
OAuth client-credential auth as the dbt_databricks profiles (see
dags/dbt/dbt_databricks/DEV_PROFILES/profiles.yml). The landing table shape
is unchanged (_FILENAME, _FILEDATE, _UPLOADDATE, JSONFIELD, or the
dataframe's own columns) -- the bronze dbt models already read JSONFIELD as
a STRING + from_json/try_variant_get (see migration/DECISIONS.md), so
JSONFIELD here is written as a STRING (json.dumps per row), not a Snowflake
VARIANT.

Not yet ported, and not safe to guess at (see migration/BLOCKERS.md):
- get_atlan_client / create_logger ARE ported (no Snowflake dependency --
  pure Atlan API client + a generic logging helper, used by getAtlan.py and
  getKanbanize.py).
- dbt_to_atlan / update_atlan_domain are NOT ported: both hardcode the
  Atlan qualifiedName prefix for the registered Snowflake connector
  ('default/snowflake/1754682100/...'), and dbt_to_atlan additionally
  queries a Snowflake-only TEL_DBT_LOG control table. Cataloging the
  Databricks assets in Atlan needs a Databricks connector registered in
  Atlan first (a human/admin action) -- tracked in migration/BLOCKERS.md.

IMPORTANT: this has not been exercised against a live Databricks warehouse
(no Databricks workspace actions were taken while converting this project --
see migration/BLOCKERS.md). Syntax-checked only; verify against a real
warehouse before relying on it.
"""
import os
import sys
import time
import json
import logging
import typing
import warnings
from datetime import datetime
from typing import IO, Tuple, Optional, List

import pandas as pd
import sqlalchemy
from azure.identity import CertificateCredential
from azure.keyvault.secrets import SecretClient
from azure.storage.blob import ContainerClient
import smtplib
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText
from email.mime.base import MIMEBase
from email import encoders
from pydantic.v1.main import ModelMetaclass
from pyatlan.client.atlan import AtlanClient

from databricks import sql as databricks_sql
from databricks.sdk.core import Config as DatabricksConfig, oauth_service_principal

#------------------------------------------------------------------------------------#

warnings.filterwarnings(
    "ignore",
    message=".*pandas only supports SQLAlchemy connectable.*",
    category=UserWarning
)

warnings.filterwarnings(
    "ignore",
    message=".*is_datetime64tz_dtype is deprecated.*",
    category=FutureWarning
)

#------------------------------------------------------------------------------------#

PUT_DATABRICKS_MAX_RETRIES = 3
PUT_DATABRICKS_RETRY_WAIT_SECONDS = 5
INSERT_BATCH_SIZE = 1000
Attachment = Tuple[str, bytes]  # (filename, raw bytes)


# Azure Key vault
def getAzureCred():

    #load env variable pointing to DEV or PROD keyvault
    azureKeyVault = os.getenv("AZURE_KEY_VAULT")
    azureClientSecret = os.getenv("AZURE_CLIENT_SECRET")
    if not bool(azureKeyVault):
        print("Azure Key vault environment variable failed to load.")
        raise Exception("AZURE_KEY_VAULT environment variable failed to load")

    CERT_PATH=os.getenv('CERTIFICATE_PATH')
    certificate_path= CERT_PATH+"spntest2024.pfx"
    tenant_id="8c433003-a081-4dfb-a631-100526250b1a"
    client_id="fc5941f1-3052-4ec6-ad3a-cc19d35818a2"

    azureKeyVaultURI = f"https://{azureKeyVault}.vault.azure.net"
    azureKeyVaultCred = CertificateCredential(tenant_id,client_id,certificate_path,password=azureClientSecret)

    return azureKeyVaultCred,azureKeyVaultURI

def getAzureSecret(secretName:str):

    azureKeyVaultCred,azureKeyVaultURI = getAzureCred()
    azureKeyVaultClient = SecretClient(vault_url=azureKeyVaultURI, credential=azureKeyVaultCred)
    azureSecret = azureKeyVaultClient.get_secret(secretName)

    return azureSecret

# databricks write to LZ (replaces getSnowFlakeConn)
def getDatabricksConn(catalog, schema, messages):
    db_host = os.environ.get('DATABRICKS_HOST')
    db_http_path = os.environ.get('DATABRICKS_HTTP_PATH')
    db_client_id = os.environ.get('DATABRICKS_CLIENT_ID')
    db_client_secret = os.environ.get('DATABRICKS_SECRET')
    conn = 'no connection'

    def credential_provider():
        config = DatabricksConfig(
            host=db_host,
            client_id=db_client_id,
            client_secret=db_client_secret,
        )
        return oauth_service_principal(config)

    try:
        conn = databricks_sql.connect(
            server_hostname=db_host,
            http_path=db_http_path,
            credentials_provider=credential_provider,
            catalog=catalog,
            schema=schema,
        )
        messages.append(f"databricks connection made to catalog: {catalog} and schema: {schema}")
    except Exception:
        messages.append('FAIL_SIGNAL')
        messages.append(f"Failed to connect to databricks catalog: {catalog} and schema: {schema}")

    return conn, messages

def putDatabricksDataFrame(db: str, schema: str, tableName: str, df: list[dict] | pd.DataFrame, fileName: str, fileDate: datetime, row_count: int | None = None):
    """A function that uploads a list of dictionaries to the JSONFIELD column, or an entire pandas DataFrame.

    `db` is the Unity Catalog catalog name (DATABRICKS_LZ_CATALOG), kept as
    `db` to match the Snowflake-side call signature (putSnowflakeDataFrame).
    """
    if row_count:
        warnings.warn("row_count parameter is deprecated; len(df) will be used instead", DeprecationWarning, stacklevel=2)
    row_count = len(df)

    messages = []
    conn,messages = getDatabricksConn(db,schema,messages)
    if conn == 'no connection':
        return messages

    for attempt in range(1, PUT_DATABRICKS_MAX_RETRIES + 1):
        try:
            uploadDate = str(datetime.now())
            fileDateString = str(fileDate)

            df_new = None
            if isinstance(df, list) and all(isinstance(d, dict) for d in df): # checks if df is json_list form (list of dictionaries)
                df = [compact_dict(d) for d in df]
                columns = ['_FILENAME','_FILEDATE','_UPLOADDATE', 'JSONFIELD']
                df_new = pd.DataFrame(columns=columns)
                df_new['JSONFIELD'] = [json.dumps(d) for d in df]
                df_new['_FILENAME'] = fileName
                df_new['_FILEDATE'] = fileDateString
                df_new['_UPLOADDATE'] = uploadDate
            elif isinstance(df, pd.DataFrame):
                headerless = list(df.columns) == list(range(len(df.columns)))
                if headerless:
                    # retrieve existing columns from the Databricks table and bind to df
                    cur = conn.cursor()
                    cur.execute(
                        f"""
                        select column_name
                        from {db}.information_schema.columns
                        where table_schema = '{schema}' and
                              table_name = '{tableName}' and
                              column_name not in ('_FILENAME', '_FILEDATE', '_UPLOADDATE')
                        order by ordinal_position
                        """
                    )
                    results = cur.fetchall()
                    db_columns = list(df.columns)
                    if results:
                        db_columns = [r[0] for r in results]
                    df.columns = db_columns
                df = df.rename(str.upper, axis='columns')
                new_columns = ['_FILENAME','_FILEDATE','_UPLOADDATE'] + list(df.columns)
                df['_FILENAME'] = fileName
                df['_FILEDATE'] = fileDateString
                df['_UPLOADDATE'] = uploadDate
                df_new = df[new_columns]

            if df_new is not None:
                _insert_dataframe(conn, db, schema, tableName, df_new)
                messages.append(f'putDatabricksDataFrame(): Insert into databricks completed for {db}, {schema}, {tableName}, {fileName}')
            else:
                messages.append(f'Unknown type of parameter df: {type(df)}')
            break  # break after successful ingestion.

        except Exception as e:
            if attempt <= PUT_DATABRICKS_MAX_RETRIES:
                messages.append(f"Error on attempt {attempt}: {e}. Retrying in {PUT_DATABRICKS_RETRY_WAIT_SECONDS} seconds...")
                time.sleep(PUT_DATABRICKS_RETRY_WAIT_SECONDS)
                continue
            else:
                print(f"Error writing to databricks: ,{fileName}")
                print(e)
                messages.append('FAIL_SIGNAL')
                messages.append(f'putDatabricksDataFrame(): Insert into databricks failed for {db}, {schema}, {tableName}, {fileName}: {e}')
                break

    try:
        conn.close()
    except Exception:
        pass

    return messages

def _insert_dataframe(conn, catalog, schema, tableName, df: pd.DataFrame):
    """Batch-insert a DataFrame via executemany, INSERT_BATCH_SIZE rows at a time."""
    columns = list(df.columns)
    col_list = ", ".join(f"`{c}`" for c in columns)
    placeholders = ", ".join(["?"] * len(columns))
    insert_sql = f"INSERT INTO {catalog}.{schema}.{tableName} ({col_list}) VALUES ({placeholders})"

    rows = [tuple(row) for row in df.itertuples(index=False, name=None)]
    cur = conn.cursor()
    for i in range(0, len(rows), INSERT_BATCH_SIZE):
        batch = rows[i:i + INSERT_BATCH_SIZE]
        cur.executemany(insert_sql, batch)

def readControlTable(db,schema,table_name):
    messages = []
    conn,messages = getDatabricksConn(db,schema,messages)
    if conn != 'no connection':
        try:
            cur=conn.cursor()
            if table_name:
                query = f"""select INCREMENTAL_END_VALUE from {db}.{schema}.CONTROLTABLE
                            WHERE TABLE_NAME = '{table_name}' order by RUN_TIME desc limit 1"""
                cur.execute(query)
                results=cur.fetchone()
                data=results[0]
                messages.append(f'readControlTable(): Read from databricks completed for {db}, {schema}, CONTROLTABLE- {data}')
            else:
                query = f"""select TABLE_NAME,INCREMENTAL_END_VALUE from {db}.{schema}.CONTROLTABLE
                            qualify(row_number() over(partition by TABLE_NAME
                            order by RUN_TIME desc)) = 1"""
                cur.execute(query)
                results = cur.fetchall()
                data = dict(results)
                messages.append(f'readControlTable(): Read from databricks completed for {db}, {schema}')
            return data,messages
        except Exception as e:
            print (f"Error reading from databricks: ,{table_name}")
            print(e)
            messages.append('FAIL_SIGNAL')
            messages.append(f'Read Data: Read from databricks failed for {db}, {schema}, {table_name}: {e}')
            return 0,messages
        finally:
            conn.close()
    return 0,messages

def getFileUploaderConfig(FILEUPLOADER_CONFIG):
    # load from teltools.json
    with open(FILEUPLOADER_CONFIG,'r') as f:
        file_uploader_json = json.load(f,strict=False)
    return file_uploader_json

# sql native client connection, use with pandas read_sql method
def getsqlconn(server,db,un,pw,chunk_size):
    try:
        conn_str = f'mssql+pyodbc://{un}:{pw}@{server}/{db}?driver=ODBC+Driver+18+for+SQL+Server'
        cnxn = sqlalchemy.create_engine(conn_str,isolation_level='READ UNCOMMITTED',connect_args={"timeout": 30,"readonly":True},echo=False).connect().execution_options(stream_results=True,max_buffer=chunk_size)
        message = f'Connection to {server}, {db} established'
        return message, cnxn
    except Exception as e:
        cnxn = None
        message = f'Connection failed for {server}, {db}: {e}'
        return message, cnxn


def compact_dict(d: dict):
    # credit: https://www.geeksforgeeks.org/python-removing-nested-none-dictionaries/
    for k, v in list(d.items()):
        if v is None:
            del d[k]
        elif isinstance(v, dict) or isinstance(type(v), ModelMetaclass):
            v = dict(v)
            d[k] = compact_dict(v)
        elif isinstance(v, list) or isinstance(v, set):
            v = list(v)
            for i, x in enumerate(v):
                if isinstance(x, dict) or isinstance(type(x), ModelMetaclass):
                    x = dict(x)
                    v[i] = compact_dict(x)
            d[k] = v
        elif 'pyatlan' in str(type(v)):
            d[k] = str(v)
        else:
            d[k] = v
    return d


def uploadToBlob(Content:str,FileName:str,TargetContainer:str,OverWrite:bool=True,Compress:bool=False,indent:int=2,encoding:str='utf-8'):
    '''
    A helper Function to Upload files Azure Blob Storage.
    Accepts the ContainerClient Object as input.
    Use for Uploading .json Files to Blob Storage.
    Can Compress Files if .gz is provided as FileName in the end or when Compress is set to True.
    '''
    import gzip
    try:
        serialize =  json.dumps(Content,indent=indent)
    except Exception as e :
        message = f'uploadToBlob(): serialization Failed for : {FileName}\nError : {str(e)}'
        print(message)
        return 1,message
    try:
        if Compress:
            if FileName.endswith('.gz'):
                serialize = gzip.compress(serialize.encode(encoding))
            else:
                serialize = gzip.compress(serialize.encode(encoding))
                FileName = FileName + '.gz'

        ContainerClient.upload_blob(TargetContainer, FileName, serialize, overwrite=OverWrite, encoding=encoding)
        message = f'uploadToBlob(): Successfully archived: {FileName}'
        print(message)

    except Exception as e :
        message = f'uploadToBlob(): Failed for : {FileName}\nError : {str(e)}'
        print(message)
        return 1,message

    return 0,message

def sendEmail(
        from_email:str,
        to_email:list|str=['ansul.x.dhiman@us.tel.com','varun.x.tiwari@us.tel.com',
                        'stanley.x.correia@us.tel.com',
                        'mohammad.x.yunus@us.tel.com','pritesh.x.gandhi@us.tel.com'],
        cc:list=['farooque.x.shaikh@us.tel.com','david.greenwell@us.tel.com','jay.spiers@us.tel.com'],
        subject:str='',
        email_content: str = '',
        attachments: Optional[List[Attachment]] = None
    ):
    '''
    A helper Function with Enables Developers to Push Notifications through python.
    Note : If no to_email field is provided, the code emails : IT-BI.DW@us.tel.com
    '''
    smtp_server = 'smtp.us.tel.com'
    smtp_port = 25

    html_content =f"""
    </html>
        <body>
            <p>{email_content}</p>
        </body>
    </html>
    """
    msg = MIMEMultipart()
    msg['From'] = from_email

    if isinstance(to_email,list):
        msg['To'] = ', '.join(to_email)
    else:
        msg['To'] = to_email

    msg['Subject'] = subject
    if cc:
        msg['Cc'] = ', '.join(cc)

    msg.attach(MIMEText(html_content, 'html'))

    if attachments:
        for attachment in attachments:
            filename = attachment.get('filename', 'attachment')
            fileobject = attachment.get('fileobject')

            if fileobject:
                fileobject.seek(0)
                file_data = fileobject.read()

                part = MIMEBase('application', 'octet-stream')
                part.set_payload(file_data)
                encoders.encode_base64(part)
                part.add_header(
                    'Content-Disposition',
                    f'attachment; filename={filename}'
                )
                msg.attach(part)

    try:
        with smtplib.SMTP(smtp_server, smtp_port) as server:
            server.sendmail(from_email, to_email, msg.as_string())
            print("Email sent successfully!")
    except Exception as e:
        print(f"Error sending email: {e}")

def loadControlTable(db,schema,RunTime,Incremental_Start_Value,Incremental_End_Value,Extraction_Start_Time,Extraction_End_Time,File_Name,MAX_FILE_DATE,ROW_COUNT):
    messages = []
    conn,messages = getDatabricksConn(db,schema,messages)
    tableName='CONTROLTABLE'
    if conn != 'no connection':
        try:
            columns = ['RUN_TIME','INCREMENTAL_START_VALUE','INCREMENTAL_END_VALUE','EXTRACTION_START_TIME','EXTRACTION_END_TIME','TABLE_NAME','MAX_FILE_DATE','ROW_COUNT']
            data = [RunTime,Incremental_Start_Value,Incremental_End_Value,Extraction_Start_Time,Extraction_End_Time,File_Name,MAX_FILE_DATE,ROW_COUNT]
            df_write = pd.DataFrame(data=[dict(zip(columns, data))])
            _insert_dataframe(conn, db, schema, tableName, df_write)
            messages.append(f'loadControlTable(): Insert into databricks completed for {db}, {schema}, {tableName}, {File_Name}')
        except Exception as e:
            print (f"Error writing to databricks: ,{File_Name}")
            print(e)
            messages.append('FAIL_SIGNAL')
            messages.append(f'loadControlTable(): Insert into databricks failed for {db}, {schema}, {tableName}, {File_Name}: {e}')
        conn.close()
    return messages

def get_atlan_client():
    atlan_token = getAzureSecret('ATLAN-ADMIN-TOKEN').value
    tenant_url = 'https://tel.atlan.com'
    client = AtlanClient(
        base_url=tenant_url,
        api_key=atlan_token,
    )
    AtlanClient.set_default_client(client)
    return client

def create_logger(name=__name__):
    logger = logging.getLogger(name)
    handler = logging.StreamHandler()
    logger.addHandler(handler)
    logger.setLevel(logging.DEBUG)
    return logger

class ConfigValidationError(Exception):
    """Custom Exception for configuration error"""
    pass
def validate_config(section,config):
    if not config:
        raise ConfigValidationError(f"Missing config for '{section}'")
    required_fields = ['fileshare','table','schema','file_pattern','is_incremental','delimiter','skip_header']
    for field in required_fields:
        if field not in config or not config:
            raise ConfigValidationError(f"Missing or blank config param '{field}' in section '{section}'")
    if 'securables' in config:
        securables = config['securables']
        if 'username' not in securables:
            raise ConfigValidationError(f"Missing or blank 'username' in section '{section}'")
        if 'password-name' not in securables:
            raise ConfigValidationError(f"Missing or blank 'password-name' in section '{section}'")

def load_config(config_file):
    """Load the configuration from a JSON file."""
    try:
        with open(config_file, 'r',encoding='utf-8') as f:
            config =  json.load(f)
            print(f"Configuration loaded successfully")
            return {"status": True, "message": "Configuration loaded successfully", "data": config}
    except Exception as e:
        print(f"Error loading configuration file: {e}")
        return {"status": False, "message": f"Error loading configuration file: {e}", "data": None}

def load_control_table(CURRENT_TIMESTAMP, Incremental_Start_Value, Incremental_End_Value, Extraction_Start_Time, Extraction_End_Time, table_name, MAX_FILE_DATE, rows_loaded, schema, db):
    """Load data into the control table in Databricks and return status messages."""
    try:
        messages = loadControlTable(
            db,
            schema,
            CURRENT_TIMESTAMP,
            Incremental_Start_Value,
            Incremental_End_Value,
            Extraction_Start_Time,
            Extraction_End_Time,
            table_name,
            MAX_FILE_DATE,
            rows_loaded
        )
        print(f'loadControlTable(): {messages}')

        if "FAIL_SIGNAL" in messages:
            return {"status": False,"message":messages}
        else:
            return {"status": True,"message":messages}
    except Exception as e:
        error_message = f"Error in load_control_table {table_name}: {e}"
        print(error_message)
        return {"status": False, "message":error_message}

def read_runtime_config(db, schema):
    try:
        msg = []
        runtimeConfig , msg = readControlTable(db,schema,None)
        print(f'read_runtime_config(): {runtimeConfig} \n')
        if "FAIL_SIGNAL" in msg:
            return {"status": False, "message":msg,"data":None}
        else:
            return {"status": True, "message":msg,"data":runtimeConfig}
    except Exception as e:
        return {"status": False, "message":e,"data":None}

def process_file_content(
        content, file_name,
        last_extraction_time, db, schema, table,
        delimiter, skip_header,
        ignore_header, section, RUN_TIME,
        dtype=None, file_format=None, sheet_name = None,
        convert_to_json = False, convert_headers_to_number = False,
        header_row = None
        ):
    """Convert content into a DataFrame and upload to Databricks."""
    import io
    messages = []
    row_count = 0
    try:
        if file_format == 'xlsx':
            if sheet_name :
                data_io = content if isinstance(content, io.BytesIO) else io.BytesIO(content)
                df = pd.read_excel(data_io, dtype=dtype, engine='openpyxl', sheet_name=sheet_name)
            else:
                data_io = content if isinstance(content, io.BytesIO) else io.BytesIO(content)
                df = pd.read_excel(data_io, dtype=dtype, engine='openpyxl')

            if ignore_header:
                df.columns = list(range(len(df.columns)))

        elif file_format == 'ndjson':
            df = [json.loads(line) for line in content.splitlines() if line.strip()]

        elif file_format == 'json' :
            df = json.loads(content)

            if isinstance(df, dict):
                df = [df]

        else:
            data_io = io.StringIO(content)

            if skip_header:
                header = None
            elif header_row:
                header = header_row
            else:
                header = 'infer'

            dtype_selection = str if dtype else None

            df = pd.read_csv(data_io, delimiter=delimiter, header=header, dtype=dtype_selection)
            if ignore_header:
                df.columns = list(range(len(df.columns)))

        if convert_headers_to_number: #shift header to row and rename header to 0,1,2 ...
            df = df.reset_index(drop=True)
            df.loc[-1] = df.columns
            df.index = df.index + 1
            df = df.sort_index()
            df.columns = range(df.shape[1])

        if file_format in ('xlsx', 'csv') or file_format is None:
            df = df.astype(str)
            df.replace('nan',None,inplace=True)

        if section.startswith('Prophet'): #aligning filename with existing process as parsed filename is used in dbt models
            file_name = f'{table}/{file_name}.gz'

        if convert_to_json:
            df = [ {k.replace("\n", " "): v for k, v in record.items()} for record in json.loads(df.to_json(orient='records')) ]

        messages = putDatabricksDataFrame(
            db=db,
            schema=schema,
            tableName=table,
            df=df,
            fileName=file_name,
            fileDate=RUN_TIME
        )
        row_count = len(df)
        if "FAIL_SIGNAL" in messages:
            return {"status": False, "message": f"Error processing file content: {file_name} Error: {messages}", "data": row_count}
        else:
            return {"status": True, "message": f"{messages}", "data":row_count}

    except Exception as e:
        print(f"Error processing file content: {file_name}, Error: {e}")
        return {"status": False, "message": f"Error processing file content: {file_name} Error: {e}", "data": row_count}

def formatFileDate(run_timestamp: datetime) -> str:
    """
    Formats a datetime object to a string with milliseconds precision (YYYY-MM-DD HH:MM:SS.sss).
    Used to align _FILEDATE in base tables and RUN_TIME in control_table.
    """
    return run_timestamp.strftime("%Y-%m-%d %H:%M:%S.%f")[:-3]
