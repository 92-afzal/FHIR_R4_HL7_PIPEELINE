import uuid
import yaml
import logging
from datetime import datetime
from snowflake_utils import get_connection, execute_sql, get_row_count
from logging_config import setup_logger  
import os


def load_sql(path):
    with open(path, "r") as f:
        return f.read()


def run_pipeline(execution_date=None):
    logger = setup_logger()
    
    with open("config.yaml") as f:
        config = yaml.safe_load(f)

        active_env = os.getenv("PIPELINE_ENV", config["env"])
        env_config = config["environments"][active_env]

        job_run_id = str(uuid.uuid4())
        execution_date = execution_date or datetime.now().date()

        logger.info(f"Starting pipeline {job_run_id} for date {execution_date}")

        conn = get_connection(env_config["snowflake"])
        cursor = conn.cursor()

    ab_config = config.get("ab_testing", {})

    try:
        # Insert job run
        execute_sql(cursor, """
            INSERT INTO hl7_db.etl_admin.job_runs
            (job_run_id, job_name, started_at, status)
            VALUES (%s, %s, CURRENT_TIMESTAMP(), 'RUNNING')
        """, (job_run_id, env_config["pipeline"]["name"]))

        for table in config["tables"]:

            logger.info(f"Processing {table['name']}")

            # -------------------------------------------------
            # A/B TESTING LOGIC
            # -------------------------------------------------
            if (
                ab_config.get("enabled")
                and table["name"] == ab_config.get("target_table")
            ):
                logger.info("A/B testing enabled for this table")

                # --- Version A ---
                logger.info("Running BASE version")
                sql_a = load_sql(f"sql/{ab_config['base_sql']}")
                sql_a = sql_a.replace("{{ execution_date }}", str(execution_date))
                sql_a = sql_a.replace("{{ target_table }}", ab_config["output_table_a"])
                execute_sql(cursor, sql_a)

                # --- Version B ---
                logger.info("Running CANDIDATE version")
                sql_b = load_sql(f"sql/{ab_config['candidate_sql']}")
                sql_b = sql_b.replace("{{ execution_date }}", str(execution_date))
                sql_b = sql_b.replace("{{ target_table }}", ab_config["output_table_b"])
                execute_sql(cursor, sql_b)

                continue  # Skip normal execution for this table

            # -------------------------------------------------
            # NORMAL EXECUTION
            # -------------------------------------------------
            sql = load_sql(f"sql/{table['sql_file']}")
            sql = sql.replace("{{ execution_date }}", str(execution_date))

            if "{{ target_table }}" in sql:
                sql = sql.replace("{{ target_table }}", table["name"])

            execute_sql(cursor, sql)

            # Optional validation
            if table.get("validate", False):
                target_table = table.get("target_table", f"hl7_db.dwh.{table['name']}")
                row_count = get_row_count(cursor, target_table)
                logger.info(f"{table['name']} row count: {row_count}")

                if row_count == 0:
                    raise Exception(f"Validation failed: {table['name']} has 0 rows")

        # Mark job success
        execute_sql(cursor, """
            UPDATE hl7_db.etl_admin.job_runs
            SET ended_at = CURRENT_TIMESTAMP(),
                status = 'SUCCESS'
            WHERE job_run_id = %s
        """, (job_run_id,))

        logger.info("Pipeline completed successfully")

    except Exception as e:
        logger.error(f"Pipeline failed: {str(e)}")

        execute_sql(cursor, """
            UPDATE hl7_db.etl_admin.job_runs
            SET ended_at = CURRENT_TIMESTAMP(),
                status = 'FAILED',
                error_message = %s
            WHERE job_run_id = %s
        """, (str(e), job_run_id))

        raise

    finally:
        cursor.close()
        conn.close()


if __name__ == "__main__":
    run_pipeline("2026-02-25")