"""Synthetic landing-zone data for domain 1 (tea_direct_purchasing) local
testing. No real data is used or required -- every row here is made up,
shaped to match the real source schema
(dags/dbt/dbt_databricks/models/_src/saph_sources.yml: SAPH.SAP_SDM_EV_A902_GMX,
SAPH.CONTROLTABLE) that
BRONZE__TEA_DIRECT_PURCHASING__SAPAPI_ZCDV_T_CMTU033_A902.sql reads.

Creates two Delta tables under a local Spark session's `spark_catalog`
catalog (standing in for DATABRICKS_LZ_CATALOG -- Spark's own session
catalog, not a real Unity Catalog). No Databricks workspace is touched.
"""
import json


def reset_schema(spark, schema="SAPH"):
    spark.sql(f"DROP SCHEMA IF EXISTS spark_catalog.{schema} CASCADE")
    spark.sql(f"CREATE SCHEMA spark_catalog.{schema}")


def _create_gmx_table(spark, schema, table="SAP_SDM_EV_A902_GMX"):
    spark.sql(f"""
        CREATE TABLE spark_catalog.{schema}.{table} (
            _FILEDATE STRING,
            _FILENAME STRING,
            _UPLOADDATE STRING,
            JSONFIELD STRING
        ) USING DELTA
    """)


def _create_controltable(spark, schema, table="CONTROLTABLE"):
    spark.sql(f"""
        CREATE TABLE spark_catalog.{schema}.{table} (
            TABLE_NAME STRING,
            RUN_TIME STRING,
            ROW_COUNT BIGINT
        ) USING DELTA
    """)


def create_tables(spark, schema="SAPH"):
    reset_schema(spark, schema)
    _create_gmx_table(spark, schema)
    _create_controltable(spark, schema)


def gmx_json(mandt="100", kappl="V", kschl="PR00", vkorg="1000", matnr="MAT-0001",
             datbi="99991231", datab="20260101", knumh="123", update_date="20260101",
             uppercase_keys=False, omit_keys=None):
    """Build a GMX JSON payload. uppercase_keys=True simulates a landing
    extract that serialized JSON keys in a different case than the
    Databricks bronze model's try_variant_get path strings expect (a
    mixed-case-sensitivity scenario). omit_keys drops keys entirely
    (simulates a field genuinely absent from a given file/batch)."""
    fields = {
        "Mandt": mandt, "KAPPL": kappl, "KSCHL": kschl, "VKORG": vkorg,
        "MATNR": matnr, "DATBI": datbi, "DATAB": datab, "KNUMH": knumh,
        "update_date": update_date,
    }
    if omit_keys:
        for k in omit_keys:
            fields.pop(k, None)
    if uppercase_keys:
        fields = {k.upper(): v for k, v in fields.items()}
    return json.dumps(fields)


def insert_gmx_rows(spark, rows, schema="SAPH", table="SAP_SDM_EV_A902_GMX"):
    """rows: list of dicts with keys _filedate, _filename, _uploaddate, jsonfield."""
    df = spark.createDataFrame(
        [(r["_filedate"], r["_filename"], r["_uploaddate"], r["jsonfield"]) for r in rows],
        schema=["_FILEDATE", "_FILENAME", "_UPLOADDATE", "JSONFIELD"],
    )
    df.write.format("delta").mode("append").saveAsTable(f"spark_catalog.{schema}.{table}")


def insert_controltable_rows(spark, rows, schema="SAPH", table="CONTROLTABLE"):
    """rows: list of dicts with keys table_name, run_time, row_count."""
    df = spark.createDataFrame(
        [(r["table_name"], r["run_time"], r.get("row_count", 0)) for r in rows],
        schema=["TABLE_NAME", "RUN_TIME", "ROW_COUNT"],
    )
    df.write.format("delta").mode("append").saveAsTable(f"spark_catalog.{schema}.{table}")
