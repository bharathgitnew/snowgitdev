"""Domain 1 (tea_direct_purchasing) end-to-end local data tests.

Runs the REAL, compiled dbt_databricks model SQL for
BRONZE__TEA_DIRECT_PURCHASING__SAPAPI_ZCDV_T_CMTU033_A902.sql against
synthetic landing-zone data on a local Spark + Delta session -- no
Databricks workspace is touched (spark_catalog is Spark's own session
catalog, not Unity Catalog), and no Snowflake file is read or modified.

Local-engine divergences from real Databricks SQL, all handled by
migration/local_test/spark_shims.py and documented there and in
migration/TESTING_REPORT.md, not in the production model file:
  - `try_variant_get` / `try_to_date` / `try_to_number`: Databricks-only
    functions, reimplemented here as Spark UDFs with matching semantics.
  - the `::TYPE` postfix cast: unsupported by Spark's parser, rewritten to
    `CAST(... AS ...)`.
  - `QUALIFY`: unsupported by Spark's parser at all, rewritten to an
    equivalent subquery + WHERE.
  - `dateadd('day', ...)`: Spark requires the unit unquoted; Databricks SQL
    accepts both forms.

One finding surfaced while building this harness WAS fixed in the
production model files (not just the local shim), because it is a genuine
conversion bug that would break on real Databricks SQL too, not merely a
local-engine difference: `SHA2('hash_me')` -- a 1-argument call, inherited
unchanged from the Snowflake original's own template-generator placeholder
-- relies on Snowflake's bit-length default (256) when the second argument
is omitted. Databricks SQL's `sha2`, like Spark's, has no such default and
requires the argument explicitly. Fixed project-wide within domain 1's 132
affected model files to `SHA2('hash_me', 256)` (256 chosen to reproduce
Snowflake's own default exactly -- this does not change behaviour on
Snowflake, which was never touched). The identical pattern exists in
~7,500 more places across the other 36 domains; flagged in
migration/TESTING_REPORT.md as a project-wide follow-up, not fixed here,
since fixing other domains is outside domain 1's scope.
"""
import os

import pytest

pyspark = pytest.importorskip("pyspark")

PROJECT_ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))  # astro_datautility
REPO_ROOT = os.path.dirname(PROJECT_ROOT)  # EnterpriseCloud-master -- migration/ lives here, a sibling of astro_datautility, not inside it
LOCAL_TEST_DIR = os.path.join(REPO_ROOT, "migration", "local_test")
MODEL_PATH = os.path.join(
    PROJECT_ROOT,
    "dags", "dbt", "dbt_databricks", "models", "tea_direct_purchasing", "bronze",
    "BRONZE__TEA_DIRECT_PURCHASING__SAPAPI_ZCDV_T_CMTU033_A902.sql",
)


@pytest.fixture(scope="module")
def spark():
    import sys
    sys.path.insert(0, LOCAL_TEST_DIR)
    os.environ.setdefault("PYSPARK_PYTHON", "python3")

    from pyspark.sql import SparkSession
    from delta import configure_spark_with_delta_pip
    import spark_shims

    builder = (
        pyspark.sql.SparkSession.builder.appName("domain1-local-test")
        .master("local[2]")
        .config("spark.sql.extensions", "io.delta.sql.DeltaSparkSessionExtension")
        .config("spark.sql.catalog.spark_catalog", "org.apache.spark.sql.delta.catalog.DeltaCatalog")
    )
    session = configure_spark_with_delta_pip(builder).getOrCreate()
    session.sparkContext.setLogLevel("ERROR")
    session.sparkContext.addPyFile(os.path.join(LOCAL_TEST_DIR, "spark_shims.py"))
    spark_shims.register_udfs(session)

    yield session
    session.stop()


@pytest.fixture()
def gen():
    import sys
    sys.path.insert(0, LOCAL_TEST_DIR)
    import generate_synthetic_data as gen_module
    return gen_module


@pytest.fixture()
def rendered_sql():
    import sys
    sys.path.insert(0, LOCAL_TEST_DIR)
    import render_model as rm
    import spark_shims

    sql = rm.render_model_file(MODEL_PATH)
    return spark_shims.adapt_sql_for_local_spark(sql)


@pytest.fixture(autouse=True)
def fresh_schema(spark, gen):
    gen.create_tables(spark)
    yield


def run_model(spark, rendered_sql):
    return spark.sql(rendered_sql).toPandas()


def test_normal_load(spark, gen, rendered_sql):
    """A single batch, single row: the whole pipeline (dedup, VARIANT
    extraction, date adjustment, final projection) runs and produces the
    one expected row with correctly mapped fields."""
    gen.insert_gmx_rows(spark, [
        {"_filedate": "20260601", "_filename": "f1.gz", "_uploaddate": "20260601010000",
         "jsonfield": gen.gmx_json(matnr="MAT-0001", datbi="99991231")},
    ])
    gen.insert_controltable_rows(spark, [
        {"table_name": "SAP_SDM_EV_A902_GMX", "run_time": "20260601", "row_count": 1},
    ])

    out = run_model(spark, rendered_sql)
    assert len(out) == 1
    row = out.iloc[0]
    assert row["MANDT"] == "100"
    assert row["KAPPL"] == "V"
    assert row["MATNR"] == "MAT-0001"
    assert row["KNUMH"] == "0000000123"  # LPAD to 10 digits
    assert row["DATBI"] == "99991231"    # no NEXT_DATAB (single row) -> falls back to raw DATBI


def test_multiple_batches_latest_batch_filter(spark, gen, rendered_sql):
    """Two HVR batches land in the source table; CONTROLTABLE records only
    the latest RUN_TIME. The model's
    `_FILEDATE::STRING = (SELECT MAX(RUN_TIME)::STRING ...)` filter must
    keep only the latest batch's rows."""
    gen.insert_gmx_rows(spark, [
        {"_filedate": "20260601", "_filename": "f1.gz", "_uploaddate": "20260601010000",
         "jsonfield": gen.gmx_json(matnr="MAT-OLD-BATCH")},
        {"_filedate": "20260602", "_filename": "f2.gz", "_uploaddate": "20260602010000",
         "jsonfield": gen.gmx_json(matnr="MAT-NEW-BATCH")},
    ])
    gen.insert_controltable_rows(spark, [
        {"table_name": "SAP_SDM_EV_A902_GMX", "run_time": "20260602", "row_count": 1},
    ])

    out = run_model(spark, rendered_sql)
    assert len(out) == 1
    assert out.iloc[0]["MATNR"] == "MAT-NEW-BATCH"


def test_incremental_rerun_is_deterministic(spark, gen, rendered_sql):
    """insert_overwrite semantics: rerunning the same compiled SELECT
    against unchanged source data must produce an identical result both
    times (no row duplication, no nondeterministic dedup winner)."""
    gen.insert_gmx_rows(spark, [
        {"_filedate": "20260601", "_filename": "f1.gz", "_uploaddate": "20260601010000",
         "jsonfield": gen.gmx_json(matnr="MAT-0001")},
    ])
    gen.insert_controltable_rows(spark, [
        {"table_name": "SAP_SDM_EV_A902_GMX", "run_time": "20260601", "row_count": 1},
    ])

    first_run = run_model(spark, rendered_sql)
    second_run = run_model(spark, rendered_sql)
    assert first_run.equals(second_run)
    assert len(first_run) == 1


def test_nulls_and_mixed_case_json_keys(spark, gen, rendered_sql):
    """try_variant_get path lookups are case-sensitive by design (matching
    real VARIANT semantics): a JSON payload with upper-cased keys doesn't
    match the model's expected mixed-case paths and yields NULLs, and a key
    omitted entirely also yields NULL -- exercised through COALESCE/LPAD
    defaulting, not just the extraction itself."""
    gen.insert_gmx_rows(spark, [
        {"_filedate": "20260601", "_filename": "f1.gz", "_uploaddate": "20260601010000",
         "jsonfield": gen.gmx_json(matnr="MAT-CASE", uppercase_keys=True)},
        {"_filedate": "20260601", "_filename": "f1.gz", "_uploaddate": "20260601010000",
         "jsonfield": gen.gmx_json(matnr="MAT-MISSING", omit_keys=["KNUMH", "DATAB"])},
    ])
    gen.insert_controltable_rows(spark, [
        {"table_name": "SAP_SDM_EV_A902_GMX", "run_time": "20260601", "row_count": 2},
    ])

    out = run_model(spark, rendered_sql).set_index("MATNR")
    # uppercase_keys=True serializes "Mandt" as "MANDT" etc; the model's
    # path is literally '$["Mandt"]', so it should NOT match -- MANDT is
    # NULL even though MATNR itself matched (the model reads MATNR via the
    # correctly-cased '$["MATNR"]' path, which is already uppercase).
    assert out.loc["MAT-CASE", "MANDT"] is None or out.loc["MAT-CASE", "MANDT"] != "100"

    missing_row = out.loc["MAT-MISSING"]
    assert missing_row["KNUMH"] == "0000000000"  # coalesce(NULL, '', 0) -> '0' -> LPAD


def test_filedate_format_mismatch_hvr_hypothesis(spark, gen, rendered_sql):
    """Domain-1 real-data root-cause hypothesis from the prior testing pass:
    if HVR writes `_FILEDATE` in a different string representation than
    what ends up in CONTROLTABLE.RUN_TIME, the latest-batch filter
    (a pure string-equality comparison, `_FILEDATE::STRING = MAX(RUN_TIME)::STRING`)
    fails to match -- silently, with no error -- and the model returns zero
    rows even though the data landed. This is exactly the shape of "pipeline
    shows green, Databricks data is empty/stale" that a complete mismatch
    against Snowflake would look like."""
    gen.insert_gmx_rows(spark, [
        # _FILEDATE written with hyphens, as some HVR configurations render
        # dates, instead of the plain yyyyMMdd form CONTROLTABLE uses.
        {"_filedate": "2026-06-01", "_filename": "f1.gz", "_uploaddate": "20260601010000",
         "jsonfield": gen.gmx_json(matnr="MAT-FORMAT-MISMATCH")},
    ])
    gen.insert_controltable_rows(spark, [
        {"table_name": "SAP_SDM_EV_A902_GMX", "run_time": "20260601", "row_count": 1},
    ])

    out = run_model(spark, rendered_sql)
    assert len(out) == 0, (
        "expected the format-mismatched row to be silently dropped by the "
        "string-equality latest-batch filter -- if this starts passing, the "
        "filter logic changed and the HVR-format hypothesis needs re-checking"
    )


def test_timezone_representation_mismatch_same_mechanism(spark, gen, rendered_sql):
    """Domain 1's SQL has no timezone-conversion function anywhere
    (convert_timezone / from_utc_timestamp / to_utc_timestamp: 0 matches) --
    there is no dedicated timezone bug to exercise. What IS exercised here is
    the same underlying fragility as the HVR-format test above: the
    latest-batch filter is a bare string comparison with no normalization,
    so ANY representational difference -- a timezone suffix included in one
    side and not the other, exactly as plausible as a pure format
    difference -- silently drops the batch."""
    gen.insert_gmx_rows(spark, [
        {"_filedate": "20260601T00:00:00Z", "_filename": "f1.gz", "_uploaddate": "20260601010000",
         "jsonfield": gen.gmx_json(matnr="MAT-TZ-SUFFIX")},
    ])
    gen.insert_controltable_rows(spark, [
        {"table_name": "SAP_SDM_EV_A902_GMX", "run_time": "20260601", "row_count": 1},
    ])

    out = run_model(spark, rendered_sql)
    assert len(out) == 0
