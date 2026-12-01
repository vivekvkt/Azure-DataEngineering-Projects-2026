from airflow import DAG
from airflow.providers.postgres.hooks.postgres import PostgresHook
from airflow.providers.snowflake.hooks.snowflake import SnowflakeHook
from airflow.operators.python import PythonOperator
from datetime import datetime, timedelta
import pandas as pd
import logging
from io import StringIO
from snowflake.connector.pandas_tools import write_pandas


# Reduce noisy logs
logging.getLogger("snowflake").setLevel(logging.ERROR)
logging.getLogger("snowflake.connector").setLevel(logging.ERROR)
logging.getLogger("airflow.providers.snowflake").setLevel(logging.ERROR)
logging.getLogger("airflow.providers.common.sql").setLevel(logging.ERROR)
logging.getLogger("airflow.hooks.base").setLevel(logging.ERROR)


# Configuration
POSTGRES_CONN_ID = "postgres_insurance"
SNOWFLAKE_CONN_ID = "snowflake_insurance"

SNOWFLAKE_DATABASE = "INSURANCE_DWH"
BRONZE_SCHEMA = "BRONZE"
CONTROL_SCHEMA = "CONTROL"

# Re-read a small period before the watermark to reduce the chance of
# missing rows that share a timestamp or arrive slightly late.
WATERMARK_OVERLAP_MINUTES = 5

# Verify these primary-key names against your actual source/target tables.
TABLE_CONFIG = {
    "CUSTOMERS": {
        "source_table": "operational.customers",
        "extract_task_id": "extract_customers",
        "xcom_key": "customers_data",
        "primary_key": "CUSTOMER_ID",
        "date_columns": ["DATE_OF_BIRTH"],
    },
    "AGENTS": {
        "source_table": "operational.agents",
        "extract_task_id": "extract_agents",
        "xcom_key": "agents_data",
        "primary_key": "AGENT_ID",
        "date_columns": ["HIRE_DATE"],
    },
    "POLICIES": {
        "source_table": "operational.policies",
        "extract_task_id": "extract_policies",
        "xcom_key": "policies_data",
        "primary_key": "POLICY_ID",
        # These were treated as epoch milliseconds in your original DAG.
        "epoch_ms_date_columns": ["START_DATE", "END_DATE"],
    },
    "CLAIMS": {
        "source_table": "operational.claims",
        "extract_task_id": "extract_claims",
        "xcom_key": "claims_data",
        "primary_key": "CLAIM_ID",
        # These were treated as epoch milliseconds in your original DAG.
        "epoch_ms_date_columns": [
            "CLAIM_DATE",
            "INCIDENT_DATE",
            "PROCESSED_DATE",
        ],
    },
}


def get_xcom_dataframe(context, task_id, xcom_key):
    """Read a DataFrame serialized as JSON from XCom."""
    ti = context["ti"]

    json_data = ti.xcom_pull(
        task_ids=task_id,
        key=xcom_key,
    )

    if json_data is None:
        raise ValueError(
            f"No XCom data found from task {task_id}, key {xcom_key}"
        )

    return pd.read_json(StringIO(json_data))


def get_snowflake_watermark(table_name):
    """Read the last successfully processed watermark for a table."""
    sf_hook = SnowflakeHook(
        snowflake_conn_id=SNOWFLAKE_CONN_ID
    )

    sql = f"""
        SELECT LAST_WATERMARK
        FROM {SNOWFLAKE_DATABASE}.{CONTROL_SCHEMA}.ETL_WATERMARKS
        WHERE TABLE_NAME = %s
    """

    result = sf_hook.get_first(
        sql,
        parameters=(table_name.upper(),),
    )

    if result is None or result[0] is None:
        raise ValueError(
            f"No valid watermark found for {table_name}. "
            "Check CONTROL.ETL_WATERMARKS."
        )

    return result[0]


# -------------------------------------------------------------------
# Extract functions
# -------------------------------------------------------------------

def extract_incremental(table_name, **context):
    """Extract rows changed since the stored Snowflake watermark."""
    config = TABLE_CONFIG[table_name]

    print(f"Extracting incremental data for {table_name}...")

    watermark = get_snowflake_watermark(table_name)
    print(f"Current {table_name} watermark: {watermark}")

    pg_hook = PostgresHook(
        postgres_conn_id=POSTGRES_CONN_ID
    )

    # Parameterized query; do not put the watermark inside a quoted
    # literal or use an unexpanded '{watermark}' placeholder.
    sql = f"""
        SELECT *
        FROM {config['source_table']}
        WHERE updated_at >= %s - INTERVAL '{WATERMARK_OVERLAP_MINUTES} minutes'
        ORDER BY updated_at
    """

    df = pg_hook.get_pandas_df(
        sql,
        parameters=(watermark,),
    )

    print(f"Extracted {len(df)} {table_name.lower()} rows")

    context["ti"].xcom_push(
        key=config["xcom_key"],
        value=df.to_json(orient="records", date_format="iso"),
    )

    return len(df)


def extract_customers(**context):
    return extract_incremental("CUSTOMERS", **context)


def extract_agents(**context):
    return extract_incremental("AGENTS", **context)


def extract_policies(**context):
    return extract_incremental("POLICIES", **context)


def extract_claims(**context):
    return extract_incremental("CLAIMS", **context)


# -------------------------------------------------------------------
# Generic incremental load function
# -------------------------------------------------------------------

def load_incremental_to_snowflake(table_name, **context):
    """
    Load extracted changes into a Snowflake staging table, MERGE them
    into the Bronze target, and advance the watermark after MERGE succeeds.
    """
    config = TABLE_CONFIG[table_name]
    source_task = config["extract_task_id"]
    xcom_key = config["xcom_key"]
    primary_key = config["primary_key"]

    target_table = table_name
    stage_table = f"{table_name}_STAGE"

    print(f"Starting incremental load for {table_name}")

    df = get_xcom_dataframe(
        context,
        source_task,
        xcom_key,
    )

    print(f"Retrieved {len(df)} rows for {table_name}")

    # An empty extraction is a successful no-op. Do not truncate staging
    # or change the watermark.
    if df.empty:
        print(f"No new or changed rows for {table_name}. Skipping load.")
        return 0

    df.columns = [str(col).upper() for col in df.columns]

    if primary_key not in df.columns:
        raise ValueError(
            f"{primary_key} is missing from extracted {table_name} data"
        )

    if "UPDATED_AT" not in df.columns:
        raise ValueError(
            f"UPDATED_AT is missing from extracted {table_name} data"
        )

    # Normalize UPDATED_AT and retain the latest version per primary key.
    df["UPDATED_AT"] = pd.to_datetime(
        df["UPDATED_AT"],
        errors="coerce",
        utc=True,
    ).dt.tz_localize(None)

    if df["UPDATED_AT"].isna().any():
        raise ValueError(
            f"{table_name} contains null/invalid UPDATED_AT values"
        )

    df = (
        df.sort_values("UPDATED_AT")
          .drop_duplicates(subset=[primary_key], keep="last")
          .reset_index(drop=True)
    )

    # Preserve the date conversions from the original DAG.
    for col in config.get("date_columns", []):
        if col in df.columns:
            df[col] = pd.to_datetime(
                df[col],
                errors="coerce",
            ).dt.date

    for col in config.get("epoch_ms_date_columns", []):
        if col in df.columns:
            df[col] = pd.to_datetime(
                df[col],
                unit="ms",
                errors="coerce",
            ).dt.date

    # Keep only columns that exist in the DataFrame. The staging tables
    # were created LIKE their corresponding Bronze target tables.
    columns = list(df.columns)

    if primary_key not in columns:
        raise ValueError(f"Primary key {primary_key} is not available")

    update_columns = [
        col for col in columns
        if col != primary_key
    ]

    if not update_columns:
        raise ValueError(
            f"No non-key columns available to update for {table_name}"
        )

    update_set = ", ".join(
        f"T.{col} = S.{col}"
        for col in update_columns
    )

    insert_columns = ", ".join(columns)
    insert_values = ", ".join(
        f"S.{col}"
        for col in columns
    )

    merge_sql = f"""
        MERGE INTO {SNOWFLAKE_DATABASE}.{BRONZE_SCHEMA}.{target_table} T
        USING {SNOWFLAKE_DATABASE}.{BRONZE_SCHEMA}.{stage_table} S
            ON T.{primary_key} = S.{primary_key}

        WHEN MATCHED THEN
            UPDATE SET {update_set}

        WHEN NOT MATCHED THEN
            INSERT ({insert_columns})
            VALUES ({insert_values})
    """

    # The watermark is based on the maximum source UPDATED_AT in this
    # batch, and is advanced only after the MERGE succeeds.
    max_watermark = df["UPDATED_AT"].max().to_pydatetime()

    sf_hook = SnowflakeHook(
        snowflake_conn_id=SNOWFLAKE_CONN_ID
    )

    conn = sf_hook.get_conn()
    cursor = conn.cursor()

    try:
        print(f"Step 1: Truncating staging table {stage_table}")

        cursor.execute(f"""
            TRUNCATE TABLE
            {SNOWFLAKE_DATABASE}.{BRONZE_SCHEMA}.{stage_table}
        """)

        print(f"Step 2: Loading {len(df)} rows into {stage_table}")

        success, nchunks, nrows, _ = write_pandas(
            conn=conn,
            df=df,
            table_name=stage_table,
            database=SNOWFLAKE_DATABASE,
            schema=BRONZE_SCHEMA,
            overwrite=False,
        )

        if not success:
            raise RuntimeError(
                f"write_pandas failed for {stage_table}"
            )

        print(
            f"Staging load complete: {nrows} rows in {nchunks} chunk(s)"
        )

        print(f"Step 3: MERGE {stage_table} into {target_table}")
        cursor.execute(merge_sql)

        print(f"Step 4: Updating watermark for {table_name}")

        cursor.execute(
            f"""
                UPDATE {SNOWFLAKE_DATABASE}.{CONTROL_SCHEMA}.ETL_WATERMARKS
                SET LAST_WATERMARK =
                    GREATEST(LAST_WATERMARK, %s)
                WHERE TABLE_NAME = %s
            """,
            (max_watermark, table_name),
        )

        if cursor.rowcount != 1:
            raise RuntimeError(
                f"Expected exactly one watermark row for {table_name}; "
                f"updated {cursor.rowcount}. Check for missing or duplicate "
                "TABLE_NAME rows in ETL_WATERMARKS."
            )

        conn.commit()

        print(
            f"{table_name} CDC load completed. "
            f"Processed {nrows} staged rows; watermark={max_watermark}"
        )

        return nrows

    except Exception:
        conn.rollback()
        logging.exception(
            "Incremental load failed for %s",
            table_name,
        )
        raise

    finally:
        cursor.close()
        conn.close()


# -------------------------------------------------------------------
# Table-specific load wrappers
# -------------------------------------------------------------------

def load_customers_to_snowflake(**context):
    return load_incremental_to_snowflake("CUSTOMERS", **context)


def load_agents_to_snowflake(**context):
    return load_incremental_to_snowflake("AGENTS", **context)


def load_policies_to_snowflake(**context):
    return load_incremental_to_snowflake("POLICIES", **context)


def load_claims_to_snowflake(**context):
    return load_incremental_to_snowflake("CLAIMS", **context)


# -------------------------------------------------------------------
# Validation function
# -------------------------------------------------------------------

def validate_data_quality(**context):
    """Validate that the four Bronze target tables contain records."""
    print("Validating data quality in Snowflake BRONZE...")

    sf_hook = SnowflakeHook(
        snowflake_conn_id=SNOWFLAKE_CONN_ID
    )

    checks = {
        "customers": (
            f"SELECT COUNT(*) FROM {SNOWFLAKE_DATABASE}.{BRONZE_SCHEMA}.CUSTOMERS"
        ),
        "agents": (
            f"SELECT COUNT(*) FROM {SNOWFLAKE_DATABASE}.{BRONZE_SCHEMA}.AGENTS"
        ),
        "policies": (
            f"SELECT COUNT(*) FROM {SNOWFLAKE_DATABASE}.{BRONZE_SCHEMA}.POLICIES"
        ),
        "claims": (
            f"SELECT COUNT(*) FROM {SNOWFLAKE_DATABASE}.{BRONZE_SCHEMA}.CLAIMS"
        ),
    }

    results = {}

    for table, sql in checks.items():
        results[table] = sf_hook.get_first(sql)[0]

    print("=" * 40)
    print("DATA QUALITY RESULTS")
    print("=" * 40)
    print(f"CUSTOMERS : {results['customers']}")
    print(f"AGENTS    : {results['agents']}")
    print(f"POLICIES  : {results['policies']}")
    print(f"CLAIMS    : {results['claims']}")
    print("=" * 40)

    if results["customers"] == 0 or results["claims"] == 0:
        raise ValueError(
            "Data validation failed: CUSTOMERS or CLAIMS has no records"
        )

    print("Data quality validation passed!")
    return results


def send_success_notification(**context):
    """Log a successful pipeline completion."""
    print("=" * 60)
    print("ETL PIPELINE COMPLETED SUCCESSFULLY!")
    print("=" * 60)
    print(f"Execution Date: {context['ds']}")
    print("Incremental data loaded to Snowflake BRONZE.")
    print("Next: dbt will transform BRONZE -> SILVER -> GOLD.")
    print("=" * 60)
    return "Pipeline completed successfully"


# -------------------------------------------------------------------
# Define DAG
# -------------------------------------------------------------------

default_args = {
    "owner": "data_engineering_team",
    "depends_on_past": False,
    "email_on_failure": False,
    "email_on_retry": False,
    "retries": 0,  # Increase after CDC testing is complete.
    "retry_delay": timedelta(minutes=1),
}

with DAG(
    dag_id="etl_postgres_to_snowflake_cdc",
    default_args=default_args,
    description=(
        "Incremental CDC-style pipeline: PostgreSQL -> "
        "Snowflake BRONZE (Insurance)"
    ),
    schedule_interval="0 2 * * *",
    start_date=datetime(2024, 10, 1),
    catchup=False,
    tags=["etl", "cdc", "postgres", "snowflake", "bronze", "insurance"],
) as dag:

    extract_customers_task = PythonOperator(
        task_id="extract_customers",
        python_callable=extract_customers,
    )

    extract_agents_task = PythonOperator(
        task_id="extract_agents",
        python_callable=extract_agents,
    )

    extract_policies_task = PythonOperator(
        task_id="extract_policies",
        python_callable=extract_policies,
    )

    extract_claims_task = PythonOperator(
        task_id="extract_claims",
        python_callable=extract_claims,
    )

    load_customers_task = PythonOperator(
        task_id="load_customers_to_snowflake",
        python_callable=load_customers_to_snowflake,
    )

    load_agents_task = PythonOperator(
        task_id="load_agents_to_snowflake",
        python_callable=load_agents_to_snowflake,
    )

    load_policies_task = PythonOperator(
        task_id="load_policies_to_snowflake",
        python_callable=load_policies_to_snowflake,
    )

    load_claims_task = PythonOperator(
        task_id="load_claims_to_snowflake",
        python_callable=load_claims_to_snowflake,
    )

    validate_task = PythonOperator(
        task_id="validate_data_quality",
        python_callable=validate_data_quality,
    )

    notify_task = PythonOperator(
        task_id="send_success_notification",
        python_callable=send_success_notification,
    )

    # Each table has an independent extract -> stage/MERGE pipeline.
    extract_customers_task >> load_customers_task
    extract_agents_task >> load_agents_task
    extract_policies_task >> load_policies_task
    extract_claims_task >> load_claims_task

    [
        load_customers_task,
        load_agents_task,
        load_policies_task,
        load_claims_task,
    ] >> validate_task >> notify_task
